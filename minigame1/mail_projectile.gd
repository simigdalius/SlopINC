extends Area2D

signal mail_delivered

@export var speed: float = 550.0          # Πόσο γρήγορα πετάει προς τα πάνω
@export var spin_speed: float = 15.0      # Πόσο γρήγορα στριφογυρίζει (σε rad/sec)
@export var shrink_speed: float = 0.85    # Πόσο γρήγορα μικραίνει

var has_hit: bool = false

func _ready() -> void:
	$Timer.start()

func _physics_process(delta: float) -> void:
	
	global_position += Vector2.UP * speed * delta
	
	
	# 3. Μικραίνει όσο προχωράει — αν γίνει πολύ μικρό, διαγράφεται
	scale -= Vector2.ONE * shrink_speed * delta
	if scale.x <= 0.15:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if has_hit:
		return
	if body.is_in_group("enemies"):
		has_hit = true
		mail_delivered.emit()
		if get_parent().has_method("spawn_hit_particles"):
			get_parent().spawn_hit_particles(global_position) # <--- ΕΔΩ!
		if body.has_method("die"):
			body.die()
		queue_free()


func _on_timer_timeout() -> void:
	print("deletys")
	queue_free()
