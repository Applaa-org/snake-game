extends Node2D

@export var player_scene: PackedScene
@export var worm_scene: PackedScene
@export var mushroom_scene: PackedScene
@export var bullet_scene: PackedScene

var player: CharacterBody2D
var score: int = 0
var game_active: bool = true

func _ready():
	spawn_player()
	spawn_worm()
	spawn_mushrooms()

func spawn_player():
	if player_scene:
		player = player_scene.instantiate()
		add_child(player)
		player.global_position = Vector2(400, 500)
		if bullet_scene:
			player.bullet_scene = bullet_scene

func spawn_worm():
	if worm_scene:
		var worm = worm_scene.instantiate()
		add_child(worm)
		worm.global_position = Vector2(100, 100)

func spawn_mushrooms():
	var screen_size = get_viewport().get_visible_rect().size
	var margin = 50
	
	for i in range(20):
		if mushroom_scene:
			var mushroom = mushroom_scene.instantiate()
			add_child(mushroom)
			
			# Random position avoiding player area
			var x = randf_range(margin, screen_size.x - margin)
			var y = randf_range(margin, screen_size.y - 200)
			mushroom.global_position = Vector2(x, y)

func add_score(points: int):
	score += points
	update_score_display()

func update_score_display():
	# This would update a UI element
	print("Score: ", score)

func _process(delta):
	# Check win condition
	if game_active:
		check_win_condition()

func check_win_condition():
	# Check if all worms are destroyed
	var worms = get_tree().get_nodes_in_group("worm")
	if worms.size() == 0:
		game_active = false
		print("You Win! Final Score: ", score)