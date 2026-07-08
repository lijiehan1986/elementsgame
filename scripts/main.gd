extends Node3D

const ElementDatabaseScript := preload("res://scripts/element_database.gd")
const VoxelWorldScript := preload("res://scripts/voxel_world.gd")
const PlayerControllerScript := preload("res://scripts/player_controller.gd")
const GameHUDScript := preload("res://scripts/game_hud.gd")

var database
var world
var player
var hud


func _ready() -> void:
	database = ElementDatabaseScript.new()
	add_child(database)
	database.load_elements()

	world = VoxelWorldScript.new()
	add_child(world)
	world.setup(database)
	
	# Add a background music placeholder or ambient sound
	var ambient := AudioStreamPlayer.new()
	ambient.name = "AmbientSound"
	add_child(ambient)
	# ambient.stream = preload("res://audio/ambient_lab.mp3") # Placeholder
	# ambient.play()

	player = PlayerControllerScript.new()
	add_child(player)
	player.setup(world, database)

	hud = GameHUDScript.new()
	add_child(hud)
	hud.setup(player, database)
