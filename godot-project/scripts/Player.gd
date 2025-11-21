extends CharacterBody2D

@export var speed: float = 300.0
@export var shoot_cooldown: float = 0.2
@export var bullet_scene: PackedScene

var can_shoot: bool = true
var screen_size: Vector2

func _ready():
	screen_size = get_viewport().get_visible_rect().size

func _process(delta):
	handle_movement()
	handle_shooting()
	constrain_to_screen()

func handle_movement():
	var direction = Vector2.ZERO
	
	# Handle both WASD and Arrow keys
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		direction.y -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		direction.y += 1
	
	# Normalize diagonal movement
	if direction.length() > 0:
		direction = direction.normalized()
	
	velocity = direction * speed
	move_and_slide()

func handle_shooting():
	if Input.is_key_pressed(KEY_SPACE) and can_shoot:
		shoot()
		can_shoot = false
		$ShootCooldown.start(shoot_cooldown)

func shoot():
	if bullet_scene:
		var bullet = bullet_scene.instantiate()
		get_parent().add_child(bullet)
		bullet.global_position = global_position + Vector2(0, -20)
		# Play shoot sound if available
		if has_node("ShootSound"):
			$ShootSound.play()

func constrain_to_screen():
	var margin = 20
	global_position.x = clamp(global_position.x, margin, screen_size.x - margin)
	global_position.y = clamp(global_position.y, margin, screen_size.y - margin)

func _on_shoot_cooldown_timeout():
	can_shoot = true