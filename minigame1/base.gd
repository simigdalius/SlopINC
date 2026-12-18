class_name BaseWindow
extends Node2D

signal window_minimized(window_node)

var is_fullscreen: bool = false
var default_position: Vector2
var default_scale: Vector2

# --- DRAG & DROP ΜΕΤΑΒΛΗΤΕΣ ---
var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
@export var drag_area: Control # Προαιρετικό: βάλε εδώ τη μπάρα τίτλου σου (π.χ. TitleBar / Header)

func _ready() -> void:
	default_position = position
	default_scale = scale
	
	# Αν όρισες drag_area (μπάρα τίτλου), συνδέουμε το gui_input του
	if drag_area:
		drag_area.gui_input.connect(_on_drag_area_gui_input)

func _on_drag_area_gui_input(event: InputEvent) -> void:
	if is_fullscreen:
		return # Να μην σέρνεται όταν είναι σε fullscreen
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		print("DRAG CLICK! pressed = ", event.pressed)
		if event.pressed:
			is_dragging = true
			drag_offset = global_position - get_global_mouse_position()
			print("DRAGGING STARTED! offset = ", drag_offset)
			if get_parent():
				get_parent().move_child(self, -1)
		else:
			is_dragging = false

func _process(_delta: float) -> void:
	if is_dragging:
		global_position = get_global_mouse_position() + drag_offset

func _input(event: InputEvent) -> void:
	if is_dragging:
		if event is InputEventMouseMotion:
			global_position = get_global_mouse_position() + drag_offset
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			is_dragging = false

func _on_close_window_pressed() -> void:
	queue_free()

func _on_hide_window_pressed() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	window_minimized.emit(self)

func _on_full_wind_pressed() -> void:
	is_fullscreen = !is_fullscreen
	if is_fullscreen:
		default_position = position # Κρατάει την τελευταία θέση πριν το fullscreen!
		position = Vector2.ZERO
		scale = Vector2(1.12, 1.12)
	else:
		position = default_position
		scale = default_scale

func restore_window() -> void:
	show()
	process_mode = Node.PROCESS_MODE_INHERIT
