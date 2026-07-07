extends SceneTree

const ElementDatabaseScript := preload("res://scripts/element_database.gd")
const VoxelWorldScript := preload("res://scripts/voxel_world.gd")
const LevelCatalogScript := preload("res://scripts/level_catalog.gd")

var failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var database = ElementDatabaseScript.new()
	get_root().add_child(database)
	database.load_elements()
	_expect(database.all_elements().size() == 118, "element database should contain 118 elements")

	var levels: Array = LevelCatalogScript.all_levels()
	_expect(levels.size() == 5, "level catalog should expose 5 current levels")

	for level in levels:
		_validate_level(database, level)

	if failures.is_empty():
		print("PLAYABILITY_OK levels=%d targets=%s" % [levels.size(), str(LevelCatalogScript.playable_target_symbols())])
		quit(0)
		return

	for failure in failures:
		push_error(failure)
	quit(1)


func _validate_level(database, level: Dictionary) -> void:
	var level_id: String = level.get("id", "")
	_expect(level_id != "", "level is missing id")
	_expect(level.has("spawn"), "%s is missing spawn" % level_id)
	_expect(level.has("look_at"), "%s is missing look_at" % level_id)
	_expect(level.has("target_symbol"), "%s is missing target_symbol" % level_id)

	var target_symbol: String = level.get("target_symbol", "")
	if target_symbol == "":
		_expect(level.get("observation_only", false), "%s has no target and must be observation_only" % level_id)
		return

	_expect(not database.get_element(target_symbol).is_empty(), "%s target %s missing from element database" % [level_id, target_symbol])

	var world = VoxelWorldScript.new()
	get_root().add_child(world)
	world.setup(database)
	_expect(world.has_element_block(target_symbol), "%s target %s is not present in the world" % [level_id, target_symbol])
	_expect(world.count_element_blocks(target_symbol) >= 1, "%s target %s has no collectable blocks" % [level_id, target_symbol])
	_expect(world.get_element_block_position(target_symbol) != Vector3i(9999, 9999, 9999), "%s target %s has no valid grid position" % [level_id, target_symbol])

	var mined: Dictionary = world.mine_element_by_symbol(target_symbol)
	_expect(mined.get("symbol", "") == target_symbol, "%s target %s could not be mined by guided fallback" % [level_id, target_symbol])
	world.queue_free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
