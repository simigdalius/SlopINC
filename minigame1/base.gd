class_name BaseWindow
extends Node2D

signal window_minimized(window_node)

var is_fullscreen: bool = false
var default_position: Vector2
var default_scale: Vector2

func _ready() -> void:
	default_position = position
	default_scale = scale

func _on_close_window_pressed() -> void:
	queue_free()

func _on_hide_window_pressed() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	window_minimized.emit(self)

func _on_full_wind_pressed() -> void:
	is_fullscreen = !is_fullscreen
	if is_fullscreen:
		position = Vector2.ZERO
		scale = Vector2(1.12, 1.12)
	else:
		position = default_position
		scale = default_scale

func restore_window() -> void:
	show()
	process_mode = Node.PROCESS_MODE_INHERIT
