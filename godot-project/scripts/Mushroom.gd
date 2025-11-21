extends Node2D

@export var max_health: int = 4
@export var size: float = 25.0

var current_health: int
var sprite: ColorRect

func _ready():
	current_health = max_health
	create_sprite()

func create_sprite():
	sprite = ColorRect.new()
	sprite.size = Vector2(size, size)
	sprite.color = Color.GREEN
	sprite.position = Vector2(-size/2, -size/2)
	add_child(sprite)
	
	# Add collision
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(size, size)
	collision.shape = shape
	add_child(collision)
	
	# Add Area2D for collision detection
	var area = Area2D.new()
	var area_collision = CollisionShape2D.new()
	area_collision.shape = shape
	area.add_child(area_collision)
	add_child(area)
	
	# Set up collision
	add_to_group("mushroom")
	area.collision_layer = 8
	area.collision_mask = 2  # Bullet layer

func take_damage(damage: int):
	current_health -= damage
	update_visual()
	
	if current_health <= 0:
		# Mushroom destroyed
		var main = get_tree().current_scene
		if main.has_method("add_score"):
			main.add_score(50)
		queue_free()
	else:
		# Mushroom hit
		var main = get_tree().current_scene
		if main.has_method("add_score"):
			main.add_score(5)

func update_visual():
	# Change color based on health
	var health_ratio = float(current_health) / float(max_health)
	sprite.color = Color.GREEN.lerp(Color.DARK_GREEN, 1.0 - health_ratio)