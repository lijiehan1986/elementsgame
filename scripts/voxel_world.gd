extends Node3D
class_name VoxelWorld

signal focused_element_changed(element: Dictionary)
signal element_mined(element: Dictionary)

	const BLOCK_SIZE := 1.0
const ELEMENT_SHADER := preload("res://shaders/element_block.gdshader")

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
	_create_water_surface()
	_create_element_regions()
	_create_workshop_marker()
	_create_scenic_props()


func _create_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-54, 38, 0)
	sun.light_color = Color("#fff0c2")
	sun.light_energy = 2.35
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(sun)

	var fill_light := OmniLight3D.new()
	fill_light.name = "ElementFillLight"
	fill_light.position = Vector3(-3.5, 5.0, 3.5)
	fill_light.light_color = Color("#8bd3ff")
	fill_light.light_energy = 0.55
	fill_light.omni_range = 13.0
	add_child(fill_light)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#2f8df0")
	sky_material.sky_horizon_color = Color("#c9eeff")
	sky_material.ground_bottom_color = Color("#274333")
	sky_material.ground_horizon_color = Color("#60c66f")
	sky_material.sun_angle_max = 16.0
	sky_material.sun_curve = 0.12
	sky.sky_material = sky_material

	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_color = Color("#dff7ff")
	environment.ambient_light_energy = 0.42
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure = 0.88
	environment.tonemap_white = 1.02
	environment.glow_enabled = true
	environment.glow_intensity = 0.42
	environment.glow_strength = 0.96
	environment.glow_bloom = 0.24
	environment.fog_enabled = true
	environment.fog_light_color = Color("#d7f2ff")
	environment.fog_density = 0.005
	environment.fog_sky_affect = 0.12
	environment.ssao_enabled = true
	environment.ssao_radius = 1.45
	environment.ssao_intensity = 1.7
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 1.14
	environment.adjustment_contrast = 1.08
	world_environment.environment = environment
	add_child(world_environment)


func _create_ground() -> void:
	for x in range(-8, 9):
		for z in range(-8, 9):
			var height := 0
			if abs(x) > 6 or abs(z) > 6:
				height = -1
			var color := Color("#4fbf58")
			if (x + z) % 5 == 0:
				color = Color("#64d95b")
			elif (x - z) % 6 == 0:
				color = Color("#36a955")
			_create_block(Vector3i(x, height, z), "", "terrain", color)
	for x in range(-3, 4):
		_create_block(Vector3i(x, 1, -5), "", "ridge", Color("#9ecb3f"))
	for x in range(2, 6):
		_create_block(Vector3i(x, 1, -4), "", "ore_ridge", Color("#687386"))
	for z in range(3, 6):
		_create_block(Vector3i(5, 1, z), "", "salt_bank", Color("#e9f0bd"))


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
	_create_block(Vector3i(-1, 1, -2), "", "workshop", Color("#61dafb"))
	_create_block(Vector3i(1, 1, -2), "", "workshop", Color("#ff7aa8"))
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
	mesh_instance.material_override = _make_material(color, block_type, element)
	body.add_child(mesh_instance)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3.ONE * BLOCK_SIZE
	shape.shape = box
	body.add_child(shape)

	if label != "" and block_type == "element":
		_create_face_label(body, label, color)
	elif label != "":
		_create_label_backplate(body)
		var label_3d := Label3D.new()
		label_3d.text = label
		label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label_3d.position = Vector3(0, 0.62, 0)
		label_3d.font_size = 72
		label_3d.outline_size = 8
		label_3d.modulate = Color("#f8fbff")
		body.add_child(label_3d)

	if block_type == "element":
		_create_element_pedestal(body, color)
		_create_block_glow(body, color)
		_create_element_aura(body, color)

	add_child(body)
	blocks[grid_position] = body
	return body


	func _make_material(color: Color, block_type: String, element: Dictionary = {}) -> Material:
		if block_type == "element":
			var mat := ShaderMaterial.new()
			mat.shader = ELEMENT_SHADER
			mat.set_shader_parameter("albedo", color)
			mat.set_shader_parameter("emission_energy", 1.5)
			mat.set_shader_parameter("pulse_speed", 1.2)
			mat.set_shader_parameter("flow_speed", 0.8)
			return mat
			
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.78
		material.metallic = 0.08
		if color.a < 1.0:
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		
		if block_type == "workshop":
			material.roughness = 0.48
			material.metallic = 0.18
			material.emission_enabled = true
			material.emission = color.lightened(0.12)
			material.emission_energy_multiplier = 0.45
		elif block_type == "ore_ridge":
			material.roughness = 0.64
			material.metallic = 0.22
		elif block_type == "salt_bank":
			material.roughness = 0.36
		elif block_type == "path":
			material.roughness = 0.5
			material.metallic = 0.02
		elif block_type == "water_rim":
			material.roughness = 0.25
			material.emission_enabled = true
			material.emission = color.lightened(0.16)
			material.emission_energy_multiplier = 0.12
		elif block_type == "console":
			material.roughness = 0.32
			material.metallic = 0.35
			material.emission_enabled = true
			material.emission = color.lightened(0.08)
			material.emission_energy_multiplier = 0.28
		return material


func _create_face_label(body: StaticBody3D, label: String, color: Color) -> void:
	var plate := MeshInstance3D.new()
	plate.name = "FaceLabelPlate"
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(0.76, 0.42, 0.035)
	plate.mesh = plate_mesh
	plate.position = Vector3(0, 0.08, 0.515)
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plate_material := StandardMaterial3D.new()
	plate_material.albedo_color = Color(0.04, 0.06, 0.13, 0.9)
	plate_material.roughness = 0.38
	plate_material.metallic = 0.05
	plate_material.emission_enabled = true
	plate_material.emission = color.darkened(0.35)
	plate_material.emission_energy_multiplier = 0.12
	plate.material_override = plate_material
	body.add_child(plate)

	var label_3d := Label3D.new()
	label_3d.name = "FaceLabel3D"
	label_3d.text = label
	label_3d.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label_3d.position = Vector3(0, 0.08, 0.536)
	label_3d.rotation_degrees = Vector3(0, 180, 0)
	label_3d.scale = Vector3(-1, 1, 1)
	label_3d.font_size = 96
	label_3d.pixel_size = 0.006
	label_3d.outline_size = 6
	label_3d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_3d.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_3d.modulate = Color("#ffffff")
	body.add_child(label_3d)


func _create_element_pedestal(body: StaticBody3D, color: Color) -> void:
	var pedestal := MeshInstance3D.new()
	pedestal.name = "ElementPedestal"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.18, 0.08, 1.18)
	pedestal.mesh = mesh
	pedestal.position = Vector3(0, -0.54, 0)
	pedestal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color.r, color.g, color.b, 0.46)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.emission_enabled = true
	material.emission = color.lightened(0.18)
	material.emission_energy_multiplier = 0.48
	pedestal.material_override = material
	body.add_child(pedestal)


func _create_label_backplate(body: StaticBody3D) -> void:
	var backplate := MeshInstance3D.new()
	backplate.name = "LabelBackplate"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.82, 0.04, 0.52)
	backplate.mesh = mesh
	backplate.position = Vector3(0, 0.515, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.04, 0.06, 0.13, 0.78)
	material.roughness = 0.35
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = Color("#1f2a44")
	material.emission_energy_multiplier = 0.12
	backplate.material_override = material
	body.add_child(backplate)


func _create_block_glow(body: StaticBody3D, color: Color) -> void:
	var glow := MeshInstance3D.new()
	glow.name = "ElementBlockGlow"
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 1.055
	glow.mesh = mesh
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color.r, color.g, color.b, 0.12)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission = color.lightened(0.28)
	material.emission_energy_multiplier = 0.36
	glow.material_override = material
	body.add_child(glow)


func _create_element_aura(body: StaticBody3D, color: Color) -> void:
	var aura := MeshInstance3D.new()
	aura.name = "ElementAura"
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 1.22
	aura.mesh = mesh
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color.r, color.g, color.b, 0.045)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.18
	aura.material_override = material
	body.add_child(aura)


func _create_collect_particles(position: Vector3, color: Color) -> void:
	var particles := GPUParticles3D.new()
	particles.name = "CollectParticles"
	particles.position = position + Vector3(0, 0.35, 0)
	particles.amount = 28
	particles.lifetime = 0.72
	particles.one_shot = true
	particles.explosiveness = 0.88
	particles.randomness = 0.42

	var process_material := ParticleProcessMaterial.new()
	process_material.direction = Vector3(0, 1, 0)
	process_material.spread = 72.0
	process_material.initial_velocity_min = 1.5
	process_material.initial_velocity_max = 3.2
	process_material.gravity = Vector3(0, -2.6, 0)
	process_material.scale_min = 0.045
	process_material.scale_max = 0.12
	process_material.color = color.lightened(0.35)
	particles.process_material = process_material

	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.045
	particle_mesh.height = 0.09
	particles.draw_pass_1 = particle_mesh
	add_child(particles)
	particles.emitting = true

	var cleanup := Timer.new()
	cleanup.one_shot = true
	cleanup.wait_time = 1.2
	cleanup.timeout.connect(func():
		if is_instance_valid(particles):
			particles.queue_free()
		cleanup.queue_free()
	)
	add_child(cleanup)
	cleanup.start()


func _create_water_surface() -> void:
	var water := MeshInstance3D.new()
	water.name = "SaltLakeWater"
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(4.4, 3.1)
	water.mesh = mesh
	water.position = Vector3(3.0, 0.54, 4.35)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.08, 0.72, 0.96, 0.62)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness = 0.18
	material.metallic = 0.0
	material.emission_enabled = true
	material.emission = Color("#20d7ff")
	material.emission_energy_multiplier = 0.26
	water.material_override = material
	add_child(water)


func _create_scenic_props() -> void:
	_create_path_tiles()
	_create_water_rim()
	_create_element_gateway()
	_create_lab_console()
	_create_background_mountains()
	_create_crystal(Vector3(3.0, 1.75, -4.65), Color("#b8d0ff"))
	_create_crystal(Vector3(4.25, 1.75, -4.55), Color("#d2a7ff"))
	_create_crystal(Vector3(5.1, 1.75, -3.15), Color("#a7f3d0"))
	_create_visual_prop(Vector3(2.2, 1.52, 5.95), Vector3(0.9, 0.35, 0.9), Color("#f8fafc"), "salt_bank")
	_create_visual_prop(Vector3(3.6, 1.52, 5.95), Vector3(0.9, 0.35, 0.9), Color("#e0f2fe"), "salt_bank")
	_create_visual_prop(Vector3(-4.9, 1.62, 1.1), Vector3(0.28, 1.15, 0.28), Color("#a78bfa"), "workshop")
	_create_visual_prop(Vector3(-3.1, 1.62, 1.1), Vector3(0.28, 1.15, 0.28), Color("#5cc8ff"), "workshop")
	_create_visual_prop(Vector3(-4.0, 2.25, 1.1), Vector3(2.2, 0.22, 0.22), Color("#c4b5fd"), "workshop")
	_create_visual_prop(Vector3(-6.4, 0.55, 4.9), Vector3(0.7, 1.1, 0.7), Color("#5d8f2f"), "terrain")
	_create_visual_prop(Vector3(-6.4, 1.35, 4.9), Vector3(1.25, 0.7, 1.25), Color("#1fa35b"), "terrain")
	_create_visual_prop(Vector3(0.0, 1.88, -3.1), Vector3(0.32, 1.6, 0.32), Color("#fde68a"), "workshop")
	_create_visual_prop(Vector3(0.0, 2.72, -3.1), Vector3(1.35, 0.22, 1.35), Color("#f97316"), "workshop")


func _create_path_tiles() -> void:
	var path_points := [
		Vector3(0.0, 0.565, 5.7),
		Vector3(0.0, 0.565, 4.6),
		Vector3(-0.7, 0.565, 3.6),
		Vector3(-1.6, 0.565, 2.8),
		Vector3(-2.6, 0.565, 2.35),
		Vector3(0.8, 0.565, 3.2),
		Vector3(1.8, 0.565, 3.8),
		Vector3(2.7, 0.565, 4.35),
	]
	for index in range(path_points.size()):
		var color := Color("#f6d37a") if index % 2 == 0 else Color("#ffe7a3")
		_create_visual_prop(path_points[index], Vector3(0.92, 0.035, 0.72), color, "path")


func _create_water_rim() -> void:
	var rim_color := Color("#e0fbff")
	_create_visual_prop(Vector3(3.0, 0.59, 2.68), Vector3(4.65, 0.08, 0.16), rim_color, "water_rim")
	_create_visual_prop(Vector3(3.0, 0.59, 6.02), Vector3(4.65, 0.08, 0.16), rim_color, "water_rim")
	_create_visual_prop(Vector3(0.68, 0.59, 4.35), Vector3(0.16, 0.08, 3.25), rim_color, "water_rim")
	_create_visual_prop(Vector3(5.32, 0.59, 4.35), Vector3(0.16, 0.08, 3.25), rim_color, "water_rim")


func _create_element_gateway() -> void:
	_create_visual_prop(Vector3(-4.95, 1.45, 1.38), Vector3(0.24, 1.75, 0.24), Color("#3b82f6"), "console")
	_create_visual_prop(Vector3(-1.05, 1.45, 1.38), Vector3(0.24, 1.75, 0.24), Color("#3b82f6"), "console")
	_create_visual_prop(Vector3(-3.0, 2.35, 1.38), Vector3(4.15, 0.24, 0.24), Color("#60a5fa"), "console")
	_create_visual_prop(Vector3(-3.0, 2.72, 1.38), Vector3(1.15, 0.2, 0.2), Color("#facc15"), "console")


func _create_lab_console() -> void:
	var console_base := _create_visual_prop(Vector3(0.55, 1.0, -3.55), Vector3(1.45, 0.55, 0.75), Color("#1e293b"), "console")
	console_base.name = "ElementGuideConsole"
	_create_visual_prop(Vector3(0.55, 1.42, -3.72), Vector3(1.05, 0.12, 0.1), Color("#38bdf8"), "console")
	_create_visual_prop(Vector3(0.2, 1.38, -3.16), Vector3(0.18, 0.18, 0.18), Color("#facc15"), "console")
	_create_visual_prop(Vector3(0.55, 1.38, -3.16), Vector3(0.18, 0.18, 0.18), Color("#22c55e"), "console")
	_create_visual_prop(Vector3(0.9, 1.38, -3.16), Vector3(0.18, 0.18, 0.18), Color("#ef4444"), "console")


func _create_background_mountains() -> void:
	var left_heights := [2, 3, 4, 3, 2]
	for i in range(left_heights.size()):
		for y in range(left_heights[i]):
			_create_visual_prop(Vector3(-7.4 + i * 0.82, y + 0.52, -6.8 - i * 0.08), Vector3(0.88, 0.96, 0.88), Color("#4f8f46").darkened(0.04 * y), "terrain")
	var right_heights := [2, 4, 5, 4, 3, 2]
	for i in range(right_heights.size()):
		for y in range(right_heights[i]):
			_create_visual_prop(Vector3(4.2 + i * 0.86, y + 0.52, -7.0 + i * 0.04), Vector3(0.9, 0.98, 0.9), Color("#6b7280").lightened(0.03 * y), "ore_ridge")
	_create_visual_prop(Vector3(-6.6, 3.15, -6.9), Vector3(1.45, 0.65, 1.45), Color("#2fb05f"), "terrain")
	_create_visual_prop(Vector3(-5.0, 4.15, -7.2), Vector3(1.35, 0.62, 1.35), Color("#1f9a5a"), "terrain")
	_create_visual_prop(Vector3(5.9, 5.55, -7.1), Vector3(1.4, 0.56, 1.4), Color("#bfc8d9"), "ore_ridge")


func _create_crystal(position: Vector3, color: Color) -> void:
	_create_visual_prop(position, Vector3(0.42, 1.1, 0.42), color, "workshop")
	_create_visual_prop(position + Vector3(0.0, 0.62, 0.0), Vector3(0.24, 0.36, 0.24), color.lightened(0.18), "workshop")


func _create_visual_prop(position: Vector3, size: Vector3, color: Color, block_type: String) -> MeshInstance3D:
	var prop := MeshInstance3D.new()
	prop.name = "ScenicProp"
	var mesh := BoxMesh.new()
	mesh.size = size
	prop.mesh = mesh
	prop.position = position
	prop.material_override = _make_material(color, block_type)
	add_child(prop)
	return prop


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
	_create_collect_particles(collider.global_position, category_colors.get(element.get("category", "nonmetal"), Color.WHITE))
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
		_create_collect_particles(block.global_position, category_colors.get(element.get("category", "nonmetal"), Color.WHITE))
		block.queue_free()
		element_mined.emit(element)
		return element
	return {}


func has_element_block(symbol: String) -> bool:
	return count_element_blocks(symbol) > 0


func count_element_blocks(symbol: String) -> int:
	var count := 0
	for grid_position in blocks.keys():
		var block = blocks[grid_position]
		if block != null and block.has_meta("element_symbol") and block.get_meta("element_symbol") == symbol:
			count += 1
	return count


func get_element_block_position(symbol: String) -> Vector3i:
	for grid_position in blocks.keys():
		var block = blocks[grid_position]
		if block != null and block.has_meta("element_symbol") and block.get_meta("element_symbol") == symbol:
			return grid_position
	return Vector3i(9999, 9999, 9999)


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
