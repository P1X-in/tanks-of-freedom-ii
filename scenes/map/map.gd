class_name GameMap
extends Node3D


const TILE_SIZE: int = 8
const GROUND_HEIGHT: int = 4


@onready var tile_box: TileBox = $"tiles/tile_box"
@onready var camera: GameCamera = $"camera"
@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var mouse_layer: MouseLayerClass = $"/root/MouseLayer"
@onready var settings: GameSettings = $"/root/Settings"

var tile_box_space_size: int
var tile_box_position: Vector2i = Vector2i(0, 0)
var tile_box_mouse: bool = false

var templates: TileTemplates = TileTemplates.new()
var model: AbstractMapModel = AbstractMapModel.new()
var builder: MapBuilder = MapBuilder.new(self)
var loader: MapLoader = MapLoader.new(self)

@onready var tiles_ground_anchor: Node3D = $"tiles/ground"
@onready var tiles_frames_anchor: Node3D = $"tiles/frames"
@onready var tiles_terrain_anchor: Node3D = $"tiles/terrain"
@onready var tiles_buildings_anchor: Node3D = $"tiles/buildings"
@onready var tiles_units_anchor: Node3D = $"tiles/units"


func _ready() -> void:
	tile_box_space_size = camera.camera_space_size - TILE_SIZE

	settings.changed.connect(_settings_changed)
	for i: String in model.tiles.keys():
		model.tiles[i].settings = settings
		settings.changed.connect(model.tiles[i]._settings_changed)

	if not settings.get_option("decorations"):
		tiles_frames_anchor.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.relative.length_squared() > 0.01:
			tile_box_mouse = true


func _physics_process(_delta: float) -> void:
	_manage_mouse_input()
	update_tile_box_position_from_camera()
	snap_tile_box()


func _manage_mouse_input() -> void:
	var gamepad_offset: Vector2 = Vector2(
		Input.get_joy_axis(0, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	)
	if gamepad_offset.length_squared() > 0.1:
		tile_box_mouse = false


func update_tile_box_position_from_camera() -> void:
	if camera.snap_tile_box_to_camera:
		tile_box_position = local_to_map(camera.get_position())


func set_tile_box_position(box_position: Vector2i) -> void:
	camera.snap_tile_box_to_camera = false
	tile_box_position = box_position


func set_mouse_box_position(box_position: Vector2i) -> void:
	if tile_box_mouse:
		set_tile_box_position(box_position)


func snap_tile_box() -> void:
	var box_position: Vector3 = tile_box.get_position()
	var placement: Vector3 = map_to_local(tile_box_position)

	placement.y = box_position.y

	tile_box.set_position(placement)


func map_to_local(queried_position: Vector2i) -> Vector3:
	return Vector3(queried_position.x * TILE_SIZE, 0, queried_position.y * TILE_SIZE)


func local_to_map(queried_position: Vector3) -> Vector2i:
	var tile_position: Vector2i = Vector2i(0, 0)

	if queried_position.x == camera.camera_space_size:
		queried_position.x = tile_box_space_size
	if queried_position.z == camera.camera_space_size:
		queried_position.z = tile_box_space_size

	var camera_position_x: int = int(queried_position.x)
	var camera_position_z: int = int(queried_position.z)

	@warning_ignore("integer_division")
	tile_position.x = (camera_position_x - (camera_position_x % TILE_SIZE)) / TILE_SIZE
	@warning_ignore("integer_division")
	tile_position.y = (camera_position_z - (camera_position_z % TILE_SIZE)) / TILE_SIZE

	return tile_position


func set_tile_box_side(side: String) -> void:
	tile_box.set_mesh_material(templates.get_side_material(side))


func show_tile_box() -> void:
	tile_box.show()


func hide_tile_box() -> void:
	tile_box.hide()


func move_camera_to_position(destination: Vector2i) -> void:
	if destination == Vector2i(-1, -1):
		return

	camera.move_camera_to_position(Vector2(destination) * TILE_SIZE + Vector2(0.5, 0.5) * TILE_SIZE)


func move_camera_to_position_if_far_away(destination: Vector2i, tolerance: int = 5, zoom: float = -1.0) -> bool:
	if zoom != -1.0:
		camera.set_camera_zoom(zoom)

	if destination == null or destination == Vector2i(-1, -1):
		return false

	camera.snap_tile_box_to_camera = true
	update_tile_box_position_from_camera()
	var adj_tol: float = tolerance * camera.get_zoom_fraction()
	if tile_box_position.distance_squared_to(destination) > (adj_tol * adj_tol) or zoom != -1.0:
		move_camera_to_position(destination)

	return true


func snap_camera_to_position(destination: Vector2) -> void:
	camera.set_camera_position(destination * TILE_SIZE + Vector2(0.5, 0.5) * TILE_SIZE)


func anchor_unit(unit: BaseUnit, unit_position: Vector2i) -> void:
	var world_position: Vector3 = map_to_local(unit_position)
	world_position.y = GROUND_HEIGHT
	tiles_units_anchor.add_child(unit)
	unit.set_position(world_position)


func detach_unit(unit: BaseUnit) -> void:
	tiles_units_anchor.remove_child(unit)


func hide_invisible_tiles() -> void:
	for i: String in model.tiles.keys():
		model.tiles[i].apply_invisibility()


func _settings_changed(key: String, new_value: Variant) -> void:
	if key == "decorations":
		if new_value:
			tiles_frames_anchor.show()
		else:
			tiles_frames_anchor.hide()
