extends CharacterBody2D

@export var follow_speed: float = 5.0       # Πόσο γρήγορα ακολουθεί τον κέρσορα
@export var turn_speed: float = 8.0         # Πόσο ομαλά στρίβει η μύτη προς τον κέρσορα
@export var sprite_angle_offset: float = 0.0 # Δοκίμασε 90.0 ή -90.0 αν το sprite κοιτάει προς τα πάνω/κάτω!
@export var bob_amplitude: float = 6.0      # Ελαφρύ κούνημα από τον αέρα
@export var bob_frequency: float = 3.0
@onready var kite_parts: Array[Sprite2D] = [$Sprite2D, $Sprite2D2, $Sprite2D3,$Sprite2D4,$Sprite2D5,$Sprite2D6,$Sprite2D7,$Sprite2D8,$Sprite2D9]
@export var flutter_amount: float = 0.18 # Πόσο έντονα ανεμίζουν (σε radians)
@export var flutter_speed: float = 8.0   # Πόσο γρήγορα ανεμίζουν

var time: float = 0.0

func _physics_process(delta: float) -> void:
	time += delta
	
	# 1. Θέση κέρσορα + ελαφρύς άνεμος
	var target_pos: Vector2 = get_global_mouse_position()
	var wind_offset := Vector2(
		sin(time * bob_frequency * 0.7) * (bob_amplitude * 0.5),
		sin(time * bob_frequency) * bob_amplitude
	)
	
	var desired_pos := target_pos + wind_offset
	var to_target := desired_pos - global_position
	
	# 2. Κίνηση προς τον κέρσορα
	velocity = to_target * follow_speed
	move_and_slide()
	# Ανεμίζει το κάθε Sprite2D με μικρή καθυστέρηση (σαν κύμα!)
	for i in range(kite_parts.size()):
		if kite_parts[i]:
			var wave = sin(time * flutter_speed - i * 1.1)
			kite_parts[i].rotation = wave * flutter_amount * (i + 1) * 0.5
	# 3. Στρίβει η μύτη προς τον κέρσορα (μόνο αν δεν είναι ήδη ακριβώς πάνω του)
	if to_target.length() > 10.0:
		var target_angle: float = to_target.angle() + deg_to_rad(sprite_angle_offset)
		rotation = lerp_angle(rotation, target_angle, turn_speed * delta)
