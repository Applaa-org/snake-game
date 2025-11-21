extends Node2D

@export var segment_count: int = 12
@export var segment_size: float = 20.0
@export var speed: float = 100.0
@export var head_color: Color = Color.RED
@export var body_color: Color = Color.ORANGE

var segments: Array[Node2D] = []
var direction: Vector2 = Vector2.RIGHT
var screen_size: Vector2
var target_positions: Array[Vector2] = []

func _ready():
	screen_size = get_viewport().get_visible_rect().size
	create_segments()
	
	# Initialize target positions
	for i in range(segment_count):
		target_positions.append(global_position)

func create_segments():
	# Create head
	var head = create_segment(head_color, true)
	segments.append(head)
	add_child(head)
	
	# Create body segments
	for i in range(segment_count - 1):
		var segment = create_segment(body_color, false)
		segments.append(segment)
		add_child(segment)
		segment.position = Vector2(-(i + 1) * segment_size, 0)

func create_segment(color: Color, is_head: bool) -> Node2D:
	var segment = Node2D.new()
	var sprite = ColorRect.new()
	sprite.size = Vector2(segment_size, segment_size)
	sprite.color = color
	sprite.position = Vector2(-segment_size/2, -segment_size/2)
	
	if is_head:
		# Make head slightly larger and add visual distinction
		sprite.size = Vector2(segment_size * 1.2, segment_size * 1.2)
		sprite.position = Vector2(-segment_size * 0.6, -segment_size * 0.6)
	
	segment.add_child(sprite)
	
	# Add collision
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = sprite.size
	collision.shape = shape
	segment.add_child(collision)
	
	# Add Area2D for collision detection
	var area = Area2D.new()
	var area_collision = CollisionShape2D.new()
	area_collision.shape = shape
	area.add_child(area_collision)
	segment.add_child(area)
	
	# Set up collision layers
	segment.add_to_group("worm")
	area.collision_layer = 4
	area.collision_mask = 2  # Bullet layer
	
	return segment

func _process(delta):
	move_worm(delta)

func move_worm(delta):
	# Update head position
	var head = segments[0]
	
	# Simple movement pattern - move right, then down, then left, etc.
	if head.global_position.x >= screen_size.x - 50:
		direction = Vector2.DOWN
	elif head.global_position.x <= 50 and direction == Vector2.LEFT:
		direction = Vector2.DOWN
	elif head.global_position.y >= screen_size.y - 100:
		if direction == Vector2.DOWN:
			direction = Vector2.LEFT if head.global_position.x > screen_size.x / 2 else Vector2.RIGHT
	
	# Move head
	head.global_position += direction * speed * delta
	
	# Update target positions for segments
	target_positions[0] = head.global_position
	
	# Make segments follow
	for i in range(1, segments.size()):
		var segment = segments[i]
		var target = target_positions[i - 1]
		var current_pos = segment.global_position
		
		# Move segment towards previous segment's position
		var distance = current_pos.distance_to(target)
		if distance > segment_size:
			var move_dir = (target - current_pos).normalized()
			segment.global_position += move_dir * speed * delta * 1.5
		
		target_positions[i] = segment.global_position

func take_damage(damage: int):
	# Remove the last segment if hit
	if segments.size() > 1:
		var last_segment = segments.pop_back()
		last_segment.queue_free()
		target_positions.pop_back()
		
		# Update score
		var main = get_tree().current_scene
		if main.has_method("add_score"):
			main.add_score(10)
	else:
		# Worm destroyed
		queue_free()
		var main = get_tree().current_scene
		if main.has_method("add_score"):
			main.add_score(100)