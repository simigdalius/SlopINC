extends BaseWindow

@onready var enemy_top: CharacterBody2D = $enemy
@onready var enemy_bottom: CharacterBody2D = $enemy2
@onready var spawn_timer: Timer = $SpawnTimer

# Εύρος τυχαίου χρόνου ανάμεσα σε κάθε spawn (σε δευτερόλεπτα)
@export var min_spawn_time: float = 1.5
@export var max_spawn_time: float = 4.0

@onready var mail_template: Area2D = $MailProjectile
@onready var delivered_label: Label = $Control/Panel/Label

var mails_delivered: int = 0
const MAILS_GOAL: int = 10

var top_spawn_pos: Vector2
var bottom_spawn_pos: Vector2

# Μεταβλητές για το Camera Shake
var shake_strength: float = 0.5
var shake_decay: float = 18.0
var original_pos: Vector2

func _ready() -> void:
	super._ready()
	original_pos = position
	
	# 1. Αποθηκεύουμε τις αρχικές θέσεις τους (πάνω και κάτω)
	top_spawn_pos = enemy_top.global_position
	bottom_spawn_pos = enemy_bottom.global_position
	
	# 2. Κρύβουμε και απενεργοποιούμε τα 2 αρχικά templates
	enemy_top.hide()
	enemy_top.process_mode = Node.PROCESS_MODE_DISABLED
	enemy_bottom.hide()
	enemy_bottom.process_mode = Node.PROCESS_MODE_DISABLED
	mail_template.hide()
	mail_template.process_mode = Node.PROCESS_MODE_DISABLED
	update_delivered_label()

	# 3. Φτιάχνουμε το SpawnTimer δυναμικά μέσα στον κώδικα
	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	
	schedule_next_spawn()

func _process(delta: float) -> void:
	if shake_strength > 0.1:
		shake_strength = lerp(shake_strength, 0.0, shake_decay * delta)
		position = original_pos + Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		position = original_pos

func add_shake(amount: float) -> void:
	shake_strength = max(shake_strength, amount)

func schedule_next_spawn() -> void:
	spawn_timer.wait_time = randf_range(min_spawn_time, max_spawn_time)
	spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	spawn_random_enemy()
	schedule_next_spawn()

func spawn_random_enemy() -> void:
	var new_enemy: CharacterBody2D
	
	# 50% πιθανότητα να βγει πάνω, 50% κάτω
	if randf() < 0.5:
		new_enemy = enemy_top.duplicate()
		new_enemy.global_position = top_spawn_pos
	else:
		new_enemy = enemy_bottom.duplicate()
		new_enemy.global_position = bottom_spawn_pos
		
	new_enemy.add_to_group("enemies")
	new_enemy.show()
	new_enemy.process_mode = Node.PROCESS_MODE_INHERIT
	add_child(new_enemy)
	
func _on_button_pressed() -> void:
	$EndOfDayPopup.hide()

func spawn_mail(start_pos: Vector2) -> void:
	var new_mail: Area2D = mail_template.duplicate()
	add_child(new_mail)
	new_mail.global_position = start_pos
	new_mail.rotation = 0.0
	new_mail.show()
	new_mail.process_mode = Node.PROCESS_MODE_INHERIT
	new_mail.mail_delivered.connect(_on_mail_delivered)
	
	# Pop effect στο shoot!
	var target_scale: Vector2 = mail_template.scale
	new_mail.scale = target_scale * 1.4
	var pop := create_tween()
	pop.tween_property(new_mail, "scale", target_scale, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# Ελαφρύ camera shake
	add_shake(3.0)

func _on_mail_delivered() -> void:
	mails_delivered += 1
	update_delivered_label()
	add_shake(8.0) # Δυνατό shake στο hit!
	
	if mails_delivered >= MAILS_GOAL:
		print("TASK 1 COMPLETE!")
		GameManager.complete_task(1)

func update_delivered_label() -> void:
	if delivered_label:
		delivered_label.text = "Mails Delivered %d/%d" % [mails_delivered, MAILS_GOAL]

func spawn_hit_particles(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	add_child(p)
	p.global_position = pos + Vector2(0, -30)
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 10
	p.lifetime = 0.35
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 140.0
	p.gravity = Vector2(0, 200)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color("ffb5a9ff") # ή όποιο χρώμα θες!
	p.emitting = true
	
	# Αυτόματη διαγραφή μόλις τελειώσουν
	await get_tree().create_timer(0.5).timeout
	p.queue_free()
