extends BaseWindow


func _ready() -> void:
	super._ready()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



	






func _on_area_2d_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label)
	$Area2D/Sprite2D.hide()
	$CharacterBody2D/Sprite2D2.show()
	$Area2D.queue_free()

func _on_area_2d_2_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label2)
	$Area2D2/Sprite2D.hide()
	$CharacterBody2D/Sprite2D3.show()
	$Area2D2.queue_free()

func _on_area_2d_3_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label3)
	$Area2D3/Sprite2D.hide()
	$CharacterBody2D/Sprite2D4.show()
	$Area2D3.queue_free()

func _on_area_2d_4_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label4)
	$Area2D4/Sprite2D.hide()
	$CharacterBody2D/Sprite2D5.show()
	$Area2D4.queue_free()

func _on_area_2d_5_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label5)
	$Area2D5/Sprite2D.hide()
	$CharacterBody2D/Sprite2D6.show()
	$Area2D5.queue_free()

func _on_area_2d_6_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label6)
	$Area2D6/Sprite2D.hide()
	$CharacterBody2D/Sprite2D7.show()
	$Area2D6.queue_free()

func _on_area_2d_7_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label7)
	$Area2D7/Sprite2D.hide()
	$CharacterBody2D/Sprite2D8.show()
	$Area2D7.queue_free()

func _on_area_2d_8_body_entered(body: Node2D) -> void:
	music()
	pop_label($Label8)
	$Area2D8/Sprite2D.hide()
	$CharacterBody2D/Sprite2D9.show()
	$Area2D8.queue_free()

func _on_button_pressed() -> void:
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://desktop/mainmenu.tscn")

func music() -> void:
	$AudioStreamPlayer.play()

func pop_label(label: Label) -> void:
	label.modulate.a = 0.0
	var target_y := label.position.y
	label.position.y = target_y + 18.0
	label.show()

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 1.0, 0.25)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "position:y", target_y, 0.25)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
	
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		$AudioStreamPlayer2.play()
