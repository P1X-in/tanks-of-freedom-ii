class_name MovementMarkers
extends Node3D

@export var map: NodePath
var map_obj: GameMap

var marker_template: PackedScene = preload("res://scenes/ui/markers/movement_marker.tscn")
var colour_materials: Dictionary[String, Resource] = {
	"neutral" : ResourceLoader.load("res://assets/materials/arne32_neutral.tres"),
	"blue" : ResourceLoader.load("res://assets/materials/arne32_blue.tres"),
	"red" : ResourceLoader.load("res://assets/materials/arne32_red.tres"),
	"green" : ResourceLoader.load("res://assets/materials/arne32_green.tres"),
	"yellow" : ResourceLoader.load("res://assets/materials/arne32_yellow.tres"),
}

var explored_tiles: Dictionary[String, int] = {}
var created_markers: Dictionary[String, MovementMarker] = {}
var tile_path: Dictionary[String, String] = {}


func _ready() -> void:
	map_obj = get_node(map)


func reset() -> void:
	explored_tiles = {}
	tile_path = {}
	destroy_markers()


func destroy_markers() -> void:
	var marker: MovementMarker
	for key: String in created_markers.keys():
		marker = created_markers[key]
		marker.hide()
		marker.queue_free()
	created_markers = {}


func show_unit_movement_markers_for_tile(tile: AbstractMapTile, ap_limit: int) -> void:
	reset()
	add_path_root(tile)
	expand_from_tile(tile, tile.unit.tile.get_move(), 0, tile.unit.tile, ap_limit)
	print(created_markers)


func mark_tile_cost(tile: AbstractMapTile, cost: int) -> void:
	explored_tiles[_get_key(tile)] = cost


func get_tile_cost(tile: AbstractMapTile) -> int:
	var key: String = _get_key(tile)
	if explored_tiles.has(key):
		return explored_tiles[key]

	return -1


func expand_from_tile(tile: AbstractMapTile, depth: int, reach_cost: int, unit: BaseUnit, ap_limit: int) -> void:
	mark_tile_cost(tile, reach_cost)

	var neighbour: AbstractMapTile
	var neighbour_cost: int

	if not marker_exists(tile.position) and tile.can_acommodate_unit(unit):
		place_movement_marker(tile.position)

	if marker_exists(tile.position):
		colour_marker(tile, unit, ap_limit)

	if depth < 1 || not tile.can_pass_through(unit) || reach_cost + 1 > ap_limit:
		return

	for key: String in tile.neighbours.keys():
		neighbour = tile.get_neighbour(key)

		neighbour_cost = get_tile_cost(neighbour)

		if neighbour_cost == -1 || neighbour_cost > reach_cost + 1:
			expand_from_tile(neighbour, depth - 1, reach_cost + 1, unit, ap_limit)
			connect_path(tile, neighbour)


func marker_exists(marker_position: Vector2i) -> bool:
	return created_markers.has(str(marker_position.x) + "_" + str(marker_position.y))


func place_movement_marker(marker_position: Vector2i) -> void:
	var new_marker: MovementMarker = marker_template.instantiate()
	add_child(new_marker)
	var placement: Vector3 = map_obj.map_to_local(marker_position)
	new_marker.set_position(placement)

	created_markers[str(marker_position.x) + "_" + str(marker_position.y)] = new_marker


func colour_marker(tile: AbstractMapTile, unit: BaseUnit, ap_limit: int) -> void:
	var marker: MovementMarker
	var key: String = _get_key(tile)

	marker = created_markers[key]

	if get_tile_cost(tile) == unit.move:
		marker.set_material(colour_materials["neutral"])
		return

	if get_tile_cost(tile) == ap_limit:
		marker.set_material(colour_materials["green"])
		return

	if tile.neighbours_enemy_unit(unit.side, unit.team) && tile.can_attack_neightbour_enemy_unit(unit) && unit.has_attacks():
		marker.set_material(colour_materials["red"])
		return

	if unit.can_capture && tile.neighbours_enemy_building(unit.side, unit.team):
		marker.set_material(colour_materials["blue"])
		return

	marker.set_material(colour_materials["green"])

func connect_path(source_tile: AbstractMapTile, destination_tile: AbstractMapTile) -> void:
	var source_key: String = _get_key(source_tile)
	var destination_key: String = _get_key(destination_tile)

	tile_path[destination_key] = source_key


func add_path_root(root_tile: AbstractMapTile) -> void:
	tile_path[_get_key(root_tile)] = ""


func _get_key(tile: AbstractMapTile) -> String:
	return str(tile.position.x) + "_" + str(tile.position.y)


func get_path_to_tile(destination_tile: AbstractMapTile) -> Array[String]:
	var path: Array[String] = []
	var key: String = _get_key(destination_tile)

	while key != "":
		path.append(key)
		key = tile_path[key]

	return path
