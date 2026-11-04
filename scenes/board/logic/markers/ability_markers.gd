class_name AbilityMarkers
extends Node3D


@export var map: NodePath
var map_obj: GameMap

var marker_template: PackedScene = preload("res://scenes/ui/markers/movement_marker.tscn")
var range_template: PackedScene = preload("res://scenes/ui/markers/range_marker.tscn")
var colour_materials: Dictionary[String, Resource] = {
	"blue" : ResourceLoader.load("res://assets/materials/arne32_blue.tres"),
	"red" : ResourceLoader.load("res://assets/materials/arne32_red.tres"),
	"green" : ResourceLoader.load("res://assets/materials/arne32_green.tres"),
	"yellow" : ResourceLoader.load("res://assets/materials/arne32_yellow.tres"),
	"black" : ResourceLoader.load("res://assets/materials/arne32_black.tres"),
	"neutral" : ResourceLoader.load("res://assets/materials/arne32_neutral.tres"),
}

var created_markers: Dictionary[String, MovementMarker] = {}
var extra_markers: Array[Node3D] = []
var tiles_in_range: Dictionary[String, AbstractMapTile] = {}
var explored_tiles_distance: Dictionary[String, int] = {}


func _ready() -> void:
	map_obj = get_node(map)


func reset() -> void:
	tiles_in_range.clear()
	destroy_markers()


func destroy_markers() -> void:
	var marker: MovementMarker
	for key: String in created_markers.keys():
		marker = created_markers[key]
		marker.hide()
		marker.queue_free()
	created_markers = {}
	for extra_marker: Node3D in extra_markers:
		extra_marker.hide()
		extra_marker.queue_free()
	extra_markers = []


func show_ability_markers_for_tile(ability: UnitAbility, tile: AbstractMapTile) -> void:
	destroy_markers()
	if ability.TYPE == "production":
		show_production_markers_for_tile(tile)
	if ability.TYPE == "hero_active" or ability.TYPE == "active":
		show_hero_markers_for_tile(tile, ability)


func show_production_markers_for_tile(tile: AbstractMapTile) -> void:
	var neighbour: AbstractMapTile
	for direction: String in tile.neighbours.keys():
		neighbour = tile.neighbours[direction]
		if neighbour.can_acommodate_unit():
			place_marker(neighbour.position)


func get_all_tiles_in_ability_range(ability: UnitAbility, tile: AbstractMapTile) -> Array[AbstractMapTile]:
	tiles_in_range.clear()
	explored_tiles_distance.clear()
	tiles_in_range[_get_key(tile)] = tile
	explored_tiles_distance[_get_key(tile)] = 0

	expand_from_tile(tile, ability.ability_range, 0)

	return tiles_in_range.values()


func show_hero_markers_for_tile(source_tile: AbstractMapTile, ability: UnitAbility) -> void:
	get_all_tiles_in_ability_range(ability, source_tile)
	_draw_ability_range(source_tile, ability.draw_range, ability.in_line)

	for tile: AbstractMapTile in tiles_in_range.values():
		if ability.is_tile_applicable(tile, source_tile):
			place_marker(tile.position, ability.marker_colour)


func expand_from_tile(tile: AbstractMapTile, depth: int, distance: int) -> void:
	if depth < 1:
		return

	var key: String
	var neighbour_distance: int = -1


	for neighbour: AbstractMapTile in tile.neighbours.values():
		key = _get_key(neighbour)
		if explored_tiles_distance.has(key):
			neighbour_distance = explored_tiles_distance[key]

		if not tiles_in_range.has(key) or (neighbour_distance != -1 and neighbour_distance > distance + 1):
			tiles_in_range[key] = neighbour
			explored_tiles_distance[key] = distance + 1
			expand_from_tile(neighbour, depth - 1, distance + 1)


func marker_exists(marker_position: Vector2i) -> bool:
	return created_markers.has(str(marker_position.x) + "_" + str(marker_position.y))


func place_marker(marker_position: Vector2i, colour: String = "green") -> void:
	var new_marker: MovementMarker = marker_template.instantiate()
	add_child(new_marker)
	var placement: Vector3 = map_obj.map_to_local(marker_position)
	new_marker.set_position(placement)

	created_markers[str(marker_position.x) + "_" + str(marker_position.y)] = new_marker
	new_marker.set_material(colour_materials[colour])


func _get_key(tile: AbstractMapTile) -> String:
	return str(tile.position.x) + "_" + str(tile.position.y)


func _draw_ability_range(source_tile: AbstractMapTile, ability_range: int, in_line: bool) -> void:
	if ability_range < 1:
		return

	var x: int
	var y: int

	for x_index: int in range(-ability_range, ability_range + 1):
		for y_index: int in range(-ability_range, ability_range + 1):
			x = source_tile.position.x + x_index
			y = source_tile.position.y + y_index

			if x < 0 or x >= map_obj.model.SIZE or y < 0 or y >= map_obj.model.SIZE:
				continue

			if not in_line and abs(x_index) + abs(y_index) == ability_range:
				if x_index <= 0:
					_place_extra_marker(Vector2(x, y), 90)
				if x_index >= 0:
					_place_extra_marker(Vector2(x, y), 270)
				if y_index <= 0:
					_place_extra_marker(Vector2(x, y), 0)
				if y_index >= 0:
					_place_extra_marker(Vector2(x, y), 180)

			if in_line and (x_index == 0 or y_index == 0) and (x_index + y_index != 0):
				if x_index == 0:
					_place_extra_marker(Vector2(x, y), 90)
					_place_extra_marker(Vector2(x, y), 270)

				if y_index == 0:
					_place_extra_marker(Vector2(x, y), 0)
					_place_extra_marker(Vector2(x, y), 180)

				if y_index == -ability_range:
					_place_extra_marker(Vector2(x, y), 0)
				if y_index == ability_range:
					_place_extra_marker(Vector2(x, y), 180)
				if x_index == -ability_range:
					_place_extra_marker(Vector2(x, y), 90)
				if x_index == ability_range:
					_place_extra_marker(Vector2(x, y), 270)


func _place_extra_marker(marker_position: Vector2i, marker_rotation: int) -> void:
	var new_marker: Node3D = range_template.instantiate()
	add_child(new_marker)
	var placement: Vector3 = map_obj.map_to_local(marker_position)
	new_marker.set_position(placement)
	new_marker.set_rotation(Vector3(0, deg_to_rad(marker_rotation), 0))

	extra_markers.append(new_marker)
