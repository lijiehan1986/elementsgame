extends CharacterBody3D
class_name PlayerController

signal focused_element_changed(element: Dictionary)
signal mined_element(element: Dictionary)

const SPEED := 4.5
const MOUSE_SENSITIVITY := 0.0024

var world: VoxelWorld
var database: ElementDatabase
var camera: Camera3D
var yaw := 0.0
var pitch := -0.25
var current_symbol := "H"
var quickbar_symbols: Array[String] = ["H", "O", "C", "Fe", "Cu", "Na", "Cl"]
var touch_move_vector := Vector2.ZERO


func setup(world_ref: VoxelWorld, element_database: ElementDatabase) -> void:
	world = world_ref
	database = element_database
	name = "Player"
	position = Vector3(0, 2.5, 7)
	_create_body()
	_create_camera()


func _create_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.7
	capsule.radius = 0.32
	collision.shape = capsule
	add_child(collision)


func _create_camera() -> void:
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.position = Vector3(0, 0.55, 0)
	camera.current = true
	add_child(camera)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	var input_vector := Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		input_vector.y -= 1
	if Input.is_key_pressed(KEY_S):
		input_vector.y += 1
	if Input.is_key_pressed(KEY_A):
		input_vector.x -= 1
	if Input.is_key_pressed(KEY_D):
		input_vector.x += 1
	input_vector += touch_move_vector
	input_vector = input_vector.limit_length(1.0)

	var basis := global_transform.basis
	var direction := (basis.x * input_vector.x) + (basis.z * input_vector.y)
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	velocity.y -= 18.0 * delta
	if is_on_floor() and Input.is_key_pressed(KEY_SPACE):
		velocity.y = 6.0
	move_and_slide()

	var element_observation := world.get_focused_element(camera)
	focused_element_changed.emit(element_observation)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * MOUSE_SENSITIVITY
		pitch = clamp(pitch - event.relative.y * MOUSE_SENSITIVITY, -1.2, 0.8)
		rotation.y = yaw
		camera.rotation.x = pitch
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			mine_button_pressed()
		if event.button_index == MOUSE_BUTTON_RIGHT:
			place_button_pressed()
	if event is InputEventKey and event.pressed:
		_select_quickbar_from_key(event.keycode)


func _select_quickbar_from_key(keycode: int) -> void:
	var number_keys := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7]
	var index := number_keys.find(keycode)
	if index >= 0 and index < quickbar_symbols.size():
		current_symbol = quickbar_symbols[index]


func mine_button_pressed() -> void:
	var element := world.mine_block(camera)
	if not element.is_empty():
		mined_element.emit(element)


func place_button_pressed() -> void:
	world.place_block(camera, current_symbol)


func set_touch_move_vector(vector: Vector2) -> void:
	touch_move_vector = vector
