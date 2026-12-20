extends CharacterBody2D

@export var speed: float = 120.0
var move_dir: Vector2 = Vector2.RIGHT # Default κατεύθυνση (αλλάζει από τον spawner)
var is_dead: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	$Timer.start()

func _physics_process(delta: float) -> void:
	velocity = move_dir * speed
	move_and_slide()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	set_physics_process(false)
	
	var col = get_node_or_null("CollisionShape2D")
	if col:
		col.set_deferred("disabled", true)
	
	# 1. Flash εφέ (στιγμιαίο άσπρο-φωτεινό)
	var flash_tween := create_tween()
	sprite.modulate = Color(3, 3, 3, 1) # Υπερφωτεινό λευκό
	flash_tween.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.12)
	
	# 2. Squash & stretch pop
	var orig_scale: Vector2 = sprite.scale
	sprite.scale = orig_scale * Vector2(1.25, 0.8)
	var scale_tween := create_tween()
	scale_tween.tween_property(sprite, "scale", orig_scale, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	$"../AudioStreamPlayer2".play()
	sprite.play("death")
	await sprite.animation_finished
	queue_free()

func _on_timer_timeout() -> void:
	die()
