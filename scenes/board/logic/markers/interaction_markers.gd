class_name InteractionMarkers
extends Node3D


@export var map: NodePath
var map_obj: GameMap

var attack_marker_template: PackedScene = preload("res://scenes/ui/markers/attack_marker.tscn")
var capture_marker_template: PackedScene = preload("res://scenes/ui/markers/capture_marker.tscn")

var created_markers: Dictionary[String, Node3D] = {}


func _ready() -> void:
	map_obj = get_node(map)


func reset() -> void:
	destroy_markers()


func destroy_markers() -> void:
	var marker: Node3D
	for key: String in created_markers.keys():
		marker = created_markers[key]
		marker.hide()
		marker.queue_free()
	created_markers = {}


func show_interaction_markers_for_tile(tile: AbstractMapTile, ap_limit: int) -> void:
	reset()
	if not tile.unit.is_present() || ap_limit < 1:
		return

	var unit: BaseUnit = tile.unit.tile
	var neighbour: AbstractMapTile
	for key: String in tile.neighbours.keys():
		neighbour = tile.get_neighbour(key)

		if should_place_attack_marker(neighbour, unit):
			mark_tile_for_attack(neighbour)

		if should_place_catpure_marker(neighbour, unit):
			mark_tile_for_capture(neighbour)


func should_place_catpure_marker(tile: AbstractMapTile, unit: BaseUnit) -> bool:
	if not tile.has_enemy_building(unit.side, unit.team):
		return false

	if unit.move < 1:
		return false

	if not unit.can_capture:
		return false

	return true


func mark_tile_for_capture(tile: AbstractMapTile) -> void:
	place_marker(capture_marker_template.instantiate(), tile)


func should_place_attack_marker(tile: AbstractMapTile, unit: BaseUnit) -> bool:
	if not tile.has_enemy_unit(unit.side, unit.team):
		return false

	if unit.move < 1 || not unit.has_attacks():
		return false

	if not unit.can_attack(tile.unit.tile):
		return false

	return true


func mark_tile_for_attack(tile: AbstractMapTile) -> void:
	place_marker(attack_marker_template.instantiate(), tile)


func place_marker(new_marker: Node3D, tile: AbstractMapTile) -> void:
	add_child(new_marker)
	var placement: Vector3 = map_obj.map_to_local(tile.position)
	new_marker.set_position(placement)

	created_markers[str(tile.position.x) + "_" + str(tile.position.y)] = new_marker
