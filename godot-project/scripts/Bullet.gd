extends Area2D

@export var speed: float = 500.0
@export var damage: int = 1

var direction: Vector2 = Vector2.UP

func _ready():
	# Connect body_entered signal
	body_entered.connect(_on_body_entered)

func _process(delta):
	position += direction * speed * delta
	
	# Remove bullet if it goes off screen
	var screen_size = get_viewport().get_visible_rect().size
	if position.y < -50 or position.y > screen_size.y + 50 or \
	   position.x < -50 or position.x > screen_size.x + 50:
		queue_free()

func _on_body_entered(body):
	if body.name.begins_with("Worm") or body.name.begins_with("Mushroom"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()