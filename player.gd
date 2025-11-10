extends CharacterBody2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var jumps_jumped = 0
var can_slide = true
var in_slide = false

var played_land_anim = false
var health := 5

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and jumps_jumped <= PlayerStats.max_jumps:
		jump()
		jumps_jumped += 1
	if is_on_floor():
		jumps_jumped = 0

	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * PlayerStats.speed
	else:
		velocity.x = move_toward(velocity.x, 0, PlayerStats.speed)

	if Input.is_action_just_pressed("jump") and is_on_wall():
		jump()

	if Input.is_action_just_pressed("slide") and can_slide:
		slide()
	elif Input.is_action_just_pressed("slide") or Input.is_action_just_pressed("jump") and in_slide:
		exit_slide()
	
	
	if is_on_floor() and not played_land_anim:
		played_land_anim = true
		animation_player.play("land")
		jump()
	if not is_on_floor():
		played_land_anim = false
	
	if Input.is_action_just_pressed("ground_pound"):
		print("uh ")
		velocity.y = 3500
	
		
	move_and_slide()
func jump():
	animation_player.play("jump")
	velocity.y = PlayerStats.jump_height

func slide():
	in_slide = true
	can_slide = false
	scale.y = 0.1
	PlayerStats.speed = 1400.0
	PlayerStats.jump_height = -1000
	$SlideTimer.start()

func exit_slide():
	can_slide = true
	in_slide = false
	scale.y = 1.0
	PlayerStats.speed = 700.0
	PlayerStats.jump_height = -600
	$SlideTimer.stop()

func _on_slide_timer_timeout() -> void:
	exit_slide()

func take_damage(amount: int):
	health -= amount
	
	if health <= 0:
		die()
	$DamageDetect/CollisionShape2D.disabled = true
	$Sprite2D.modulate.a = 50.0
	await get_tree().create_timer(1.5).timeout
	$Sprite2D.modulate.a = 255.0
	$DamageDetect/CollisionShape2D.disabled = false
func die():
	hide()

func _on_damage_detect_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		take_damage(1)
		print(health)
	


func _on_damage_detect_area_entered(area: Area2D) -> void:
	if area.is_in_group("head_detect"):
		print("gone")
		area.get_parent().queue_free()
		jump()
