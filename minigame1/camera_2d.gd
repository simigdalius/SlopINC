extends Camera2D


var shake_strength: float = 0.0
var shake_decay: float = 18.0
var original_pos: Vector2

func _ready() -> void:
	original_pos = position # ή $Camera2D.offset αν χρησιμοποιείς Camera2D
	# ... (ο υπόλοιπος κώδικάς σου) ...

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
