extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const WALL_SLIDE_SPEED = 80.0
const WALL_JUMP_PUSH = 350.0
const WALL_JUMP_LOCK_TIME = 0.14

var wall_jump_timer: float = 0.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("a", "d")
	
	# Animations ανάλογα με την κατεύθυνση
	if direction < 0:
		$AnimatedSprite2D.play("moveL")
	elif direction > 0:
		$AnimatedSprite2D.play("moveR")
	else:
		$AnimatedSprite2D.play("Default")
	
	if wall_jump_timer > 0.0:
		wall_jump_timer -= delta

	# 1. Βαρύτητα & Wall Slide (γλίστρημα στον τοίχο)
	if not is_on_floor():
		if is_on_wall() and velocity.y > 0:
			velocity.y = min(velocity.y + get_gravity().y * delta * 0.2, WALL_SLIDE_SPEED)
		else:
			velocity += get_gravity() * delta

	# 2. Jump & Wall Jump (με kick-off)
	if Input.is_action_just_pressed("space"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif is_on_wall():
			velocity.y = JUMP_VELOCITY
			velocity.x = get_wall_normal().x * WALL_JUMP_PUSH
			wall_jump_timer = WALL_JUMP_LOCK_TIME

	# 3. Οριζόντια κίνηση
	if wall_jump_timer <= 0.0:
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider and collider.name.begins_with("file"):
			if get_parent().has_method("collect_file"):
				get_parent().collect_file(collider)
