extends CharacterBody2D

var speed = 100

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if not $Right.is_colliding():
		speed = -100
	if not $Left.is_colliding():
		speed = 100

	velocity.x = speed
	move_and_slide()
