extends BaseWindow # ή extends Node2D, ό,τι έχεις ήδη

@onready var destroyed_label: Label = $Control/Panel/Label # Σύνδεσε το "Corrupted Files Destroyed 0/10" label από τον Inspector!
@export var pop_height: float = 55.0 # Πόσα pixels ανεβαίνει προς τα πάνω (πείραξέ το αν χρειάζεται!)
@export var pop_speed: float = 0.12 # Πόσο γρήγορα ανεβαίνει/κατεβαίνει
@export var stay_up_time: float = 0.65 # Πόση ώρα μένει πάνω πριν κατέβει μόνο του
@export var min_spawn_delay: float = 0.5
@export var max_spawn_delay: float = 1.2

var destroyed_count: int = 0
const DESTROY_GOAL: int = 10

@onready var files_container: Node2D = $CorruptedFiles
var files: Array[Node2D] = []
var base_positions: Dictionary = {}
var active_files: Dictionary = {} # Κρατάει ποια είναι ήδη "έξω" για να μη διπλοχτυπηθούν

var spawn_timer: Timer

func _ready() -> void:
	super._ready()
	update_label()
	
	# 1. Μαζεύουμε αυτόματα και τα 6 corrupted files
	for child in files_container.get_children():
		if child is CollisionObject2D:
			files.append(child)
			base_positions[child] = child.position
			active_files[child] = false
			child.hide() # Ξεκινάνε κρυμμένα μέσα στα δοχεία
			
			# Συνδέουμε το αριστερό κλικ σε κάθε corrupted file!
			child.input_event.connect(_input.bind(child))
	
	# 2. Φτιάχνουμε το spawn timer δυναμικά
	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	schedule_next_pop()

func schedule_next_pop() -> void:
	if destroyed_count >= DESTROY_GOAL:
		return
	spawn_timer.wait_time = randf_range(min_spawn_delay, max_spawn_delay)
	spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	if destroyed_count >= DESTROY_GOAL:
		return
		
	# Διαλέγουμε ένα τυχαίο file που ΔΕΝ είναι ήδη έξω
	var available: Array[Node2D] = []
	for f in files:
		if not active_files[f]:
			available.append(f)
			
	if available.size() > 0:
		var chosen: Node2D = available.pick_random()
		pop_up_file(chosen)
		
	schedule_next_pop()

func pop_up_file(file_node: Node2D) -> void:
	active_files[file_node] = true
	var start_pos: Vector2 = base_positions[file_node]
	var up_pos: Vector2 = start_pos + Vector2(0, -pop_height)
	
	file_node.position = start_pos
	file_node.modulate = Color(1, 1, 1, 1)
	file_node.show()
	
	# Ανεβαίνει γρήγορα!
	var tween := create_tween()
	tween.tween_property(file_node, "position", up_pos, pop_speed).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(stay_up_time)
	# Κατεβαίνει γρήγορα!
	tween.tween_property(file_node, "position", start_pos, pop_speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		if active_files[file_node]: # Αν δεν το χτύπησε ήδη ο παίκτης
			file_node.hide()
			active_files[file_node] = false
	)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos := get_global_mouse_position()
		for f in files:
			if active_files[f]:
				var sprite := f.get_node_or_null("Sprite2D") as Sprite2D
				if sprite and sprite.get_rect().has_point(sprite.to_local(mouse_pos)):
					hit_file(f)
					break # Σταματάει ώστε να μη χτυπήσει 2 ταυτόχρονα

func hit_file(file_node: Node2D) -> void:
	active_files[file_node] = false # Να μην μπορεί να το ξαναπατήσει όσο κατεβαίνει
	
	destroyed_count += 1
	update_label()
	
	# Μικρό flash & γρήγορο εξαφάνισμα
	file_node.modulate = Color(3, 1, 1, 1) # Κόκκινο/λευκό flash
	var tween := create_tween()
	tween.tween_property(file_node, "position", base_positions[file_node], 0.08)
	tween.tween_callback(func():
		file_node.hide()
		file_node.modulate = Color(1, 1, 1, 1)
	)
	
	if destroyed_count >= DESTROY_GOAL:
		print("TASK 3 COMPLETE!")
		GameManager.complete_task(3)

func update_label() -> void:
	if destroyed_label:
		destroyed_label.text = "Corrupted Files Destroyed %d/%d" % [destroyed_count, DESTROY_GOAL]

func _on_button_pressed() -> void:
	$EndOfDayPopup.hide()
