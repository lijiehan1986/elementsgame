extends Node3D

const ElementDatabaseScript := preload("res://scripts/element_database.gd")
const VoxelWorldScript := preload("res://scripts/voxel_world.gd")
const PlayerControllerScript := preload("res://scripts/player_controller.gd")
const GameHUDScript := preload("res://scripts/game_hud.gd")

var database: ElementDatabase
var world: VoxelWorld
var player: PlayerController
var hud: GameHUD


func _ready() -> void:
	database = ElementDatabaseScript.new()
	add_child(database)
	database.load_elements()

	world = VoxelWorldScript.new()
	add_child(world)
	world.setup(database)

	player = PlayerControllerScript.new()
	add_child(player)
	player.setup(world, database)

	hud = GameHUDScript.new()
	add_child(hud)
	hud.setup(player, database)
