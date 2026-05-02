extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -250.0

@export var bullet :PackedScene

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Gun following mouse
	$GunRotation.look_at(get_viewport().get_mouse_position())

	# Spawn bullet
	if Input.is_action_just_pressed("Fire"):
		var spawnedBullet = bullet.instantiate()
		spawnedBullet.global_position = $GunRotation/BulletSpawn.global_position
		spawnedBullet.rotation_degrees = $GunRotation.rotation_degrees
		get_tree().root.add_child(spawnedBullet)

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		if direction == -1:
			$AnimatedSprite2D.flip_h = false
		else:
			$AnimatedSprite2D.flip_h = true
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
