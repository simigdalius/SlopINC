extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0


@onready var hand: Sprite2D = $hand

var is_throwing: bool = false
var hand_tween: Tween
# 1. Αρχική στάση (Rest)
const HAND_REST_POS := Vector2(275.556, 476.667)
const HAND_REST_ROT := 0.0

# 2. Φόρα προς τα πίσω (Wind-up στο -)
const HAND_BACK_POS := Vector2(257.778, 488.889)
const HAND_BACK_ROT := -33.7

# 3. Εκτόξευση προς τα μπροστά (Launch στο +)
const HAND_FWD_POS := Vector2(275.556, 462.222)
const HAND_FWD_ROT := 25.3
const MAIL_OFFSET := Vector2(0, -120) # Πείραξε αυτούς τους αριθμούς! (-y πάει πιο πάνω, +x πιο δεξιά) # Πείραξε αυτούς τους αριθμούς! (-y πάει πιο πάνω, +x πιο δεξιά)

func _ready() -> void:
	hand.position = HAND_REST_POS
	hand.rotation_degrees = HAND_REST_ROT

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("a", "d")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if Input.is_action_just_pressed("space") and not is_throwing:
		$"../AudioStreamPlayer".play()
		throw_hand()

	move_and_slide()



func throw_hand() -> void:
	is_throwing = true
	
	# Φάση 1: Φόρα προς τα πίσω (-)
	var back_tween := create_tween().set_parallel(true)
	back_tween.tween_property(hand, "position", HAND_BACK_POS, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	back_tween.tween_property(hand, "rotation_degrees", HAND_BACK_ROT, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await back_tween.finished
	
	
	# Φάση 2: Γρήγορη εκτόξευση προς τα μπροστά (+)
	var fwd_tween := create_tween().set_parallel(true)
	fwd_tween.tween_property(hand, "position", HAND_FWD_POS, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fwd_tween.tween_property(hand, "rotation_degrees", HAND_FWD_ROT, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await fwd_tween.finished

	# Πετάει το mail ΑΦΟΥ το χέρι έχει φτάσει μπροστά!
	if get_parent().has_method("spawn_mail"):
		get_parent().spawn_mail(hand.global_position + Vector2(0, -30))
	# Φάση 3: Επιστροφή στην αρχική στάση (0°)
	var rest_tween := create_tween().set_parallel(true)
	rest_tween.tween_property(hand, "position", HAND_REST_POS, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	rest_tween.tween_property(hand, "rotation_degrees", HAND_REST_ROT, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await rest_tween.finished
	
	is_throwing = false
