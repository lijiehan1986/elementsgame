extends Node3D
class_name VoxelWorld

signal focused_element_changed(element: Dictionary)
signal element_mined(element: Dictionary)

const BLOCK_SIZE := 1.0

var database
var blocks: Dictionary = {}

var category_colors := {
	"nonmetal": Color("#5cc8ff"),
	"noble_gas": Color("#9b8cff"),
	"alkali_metal": Color("#ffb84d"),
	"alkaline_earth_metal": Color("#ffd166"),
	"transition_metal": Color("#8aa0b8"),
	"post_transition_metal": Color("#7bd88f"),
	"metalloid": Color("#66d9c9"),
	"halogen": Color("#ff7aa8"),
	"lanthanide": Color("#d8a7ff"),
	"actinide": Color("#ff8a65"),
}


func setup(element_database) -> void:
	database = element_database
	_create_lighting()
	_create_ground()
	_create_element_regions()
	_create_workshop_marker()


func _create_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_energy = 2.1
	add_child(sun)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#8ed7ff")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#cfefff")
	environment.ambient_light_energy = 0.65
	world_environment.environment = environment
	add_child(world_environment)


func _create_ground() -> void:
	for x in range(-8, 9):
		for z in range(-8, 9):
			var height := 0
			if abs(x) > 6 or abs(z) > 6:
				height = -1
			_create_block(Vector3i(x, height, z), "", "terrain", Color("#6cc46e"))
	for x in range(-3, 4):
		_create_block(Vector3i(x, 1, -5), "", "ridge", Color("#a7c957"))


func _create_element_regions() -> void:
	# Starter elements are placed as real in-world blocks so the child gets a Minecraft-like scene experience.
	_create_element_block("H", Vector3i(-4, 1, 2))
	_create_element_block("O", Vector3i(-3, 1, 2))
	_create_element_block("C", Vector3i(-2, 1, 2))
	_create_element_block("Fe", Vector3i(3, 1, -3))
	_create_element_block("Cu", Vector3i(4, 1, -3))
	_create_element_block("Na", Vector3i(2, 1, 4))
	_create_element_block("Cl", Vector3i(3, 1, 4))


func _create_workshop_marker() -> void:
	_create_block(Vector3i(0, 1, -2), "工坊", "workshop", Color("#f7c948"))


func _create_element_block(symbol: String, grid_position: Vector3i) -> void:
	var element: Dictionary = database.get_element(symbol)
	var color: Color = category_colors.get(element.get("category", "nonmetal"), Color.WHITE)
	_create_block(grid_position, symbol, "element", color, element)


func _create_block(grid_position: Vector3i, label: String, block_type: String, color: Color, element: Dictionary = {}) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Block_%s_%s_%s" % [grid_position.x, grid_position.y, grid_position.z]
	body.position = Vector3(grid_position.x, grid_position.y, grid_position.z) * BLOCK_SIZE
	body.set_meta("grid_position", grid_position)
	body.set_meta("block_type", block_type)
	if not element.is_empty():
		body.set_meta("element_symbol", element["symbol"])

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * BLOCK_SIZE
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	material.metallic = 0.1 if block_type != "element" else 0.35
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3.ONE * BLOCK_SIZE
	shape.shape = box
	body.add_child(shape)

	if label != "":
		var label_3d := Label3D.new()
		label_3d.text = label
		label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label_3d.position = Vector3(0, 0.62, 0)
		label_3d.font_size = 72
		label_3d.outline_size = 8
		body.add_child(label_3d)

	add_child(body)
	blocks[grid_position] = body
	return body


func get_focused_element(camera: Camera3D) -> Dictionary:
	var hit := _raycast_from_camera(camera)
	if hit.is_empty():
		return {}
	var collider = hit.get("collider")
	if collider != null and collider.has_meta("element_symbol"):
		return database.get_element(collider.get_meta("element_symbol"))
	return {}


func mine_block(camera: Camera3D) -> Dictionary:
	var hit := _raycast_from_camera(camera)
	if hit.is_empty():
		return {}
	var collider = hit.get("collider")
	if collider == null or not collider.has_meta("grid_position"):
		return {}
	if not collider.has_meta("element_symbol"):
		return {}
	var element: Dictionary = database.get_element(collider.get_meta("element_symbol"))
	var grid_position: Vector3i = collider.get_meta("grid_position")
	blocks.erase(grid_position)
	collider.queue_free()
	element_mined.emit(element)
	return element


func mine_element_by_symbol(target_symbol: String) -> Dictionary:
	if target_symbol == "":
		return {}
	for grid_position in blocks.keys():
		var block = blocks[grid_position]
		if block == null or not block.has_meta("element_symbol"):
			continue
		if block.get_meta("element_symbol") != target_symbol:
			continue
		var element: Dictionary = database.get_element(target_symbol)
		blocks.erase(grid_position)
		block.queue_free()
		element_mined.emit(element)
		return element
	return {}


func place_block(camera: Camera3D, symbol: String) -> void:
	var hit := _raycast_from_camera(camera)
	if hit.is_empty() or symbol == "":
		return
	var hit_position: Vector3 = hit.position
	var normal: Vector3 = hit.normal
	var grid_position := Vector3i(roundi(hit_position.x + normal.x * 0.55), roundi(hit_position.y + normal.y * 0.55), roundi(hit_position.z + normal.z * 0.55))
	if blocks.has(grid_position):
		return
	_create_element_block(symbol, grid_position)


func _raycast_from_camera(camera: Camera3D) -> Dictionary:
	if camera == null:
		return {}
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z * 6.0)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	return get_world_3d().direct_space_state.intersect_ray(query)
