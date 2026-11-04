class_name AIPathfinder


var visited_tiles: Dictionary[String, AbstractMapTile] = {}
var explored_tiles: Dictionary[String, int] = {}
var tile_path: Dictionary[String, String] = {}

var enemy_units: Dictionary[String, AbstractMapTile] = {}
var enemy_buildings: Dictionary[String, AbstractMapTile] = {}
var own_units: Dictionary[String, AbstractMapTile] = {}
var own_buildings: Dictionary[String, AbstractMapTile] = {}
var allied_units: Dictionary[String, AbstractMapTile] = {}
var allied_buildings: Dictionary[String, AbstractMapTile] = {}


func reset() -> void:
	visited_tiles = {}
	explored_tiles = {}
	tile_path = {}
	enemy_units = {}
	enemy_buildings = {}
	own_units = {}
	own_buildings = {}
	allied_units = {}
	allied_buildings = {}


func explore(source_tile: AbstractMapTile, distance: int) -> void:
	reset()
	add_path_root(source_tile)
	expand_from_tile(source_tile, distance, 0, source_tile.unit.tile)


func mark_tile_cost(tile: AbstractMapTile, cost: int) -> void:
	visited_tiles[_get_key(tile)] = tile
	explored_tiles[_get_key(tile)] = cost


func get_tile_cost(tile: AbstractMapTile) -> int:
	var key: String = _get_key(tile)
	if explored_tiles.has(key):
		return explored_tiles[key]

	return -1


func expand_from_tile(tile: AbstractMapTile, depth: int, reach_cost: int, unit: BaseUnit) -> void:
	mark_tile_cost(tile, reach_cost)

	var neighbour: AbstractMapTile
	var neighbour_cost: int

	if not tile.can_acommodate_unit(unit):
		_scout_tile(tile, unit.side, unit.team)

	if not tile.can_pass_through(unit):
		return

	if depth < 1:
		return

	for key: String in tile.neighbours.keys():
		neighbour = tile.get_neighbour(key)

		neighbour_cost = get_tile_cost(neighbour)

		if neighbour_cost == -1 || neighbour_cost > reach_cost + 1:
			expand_from_tile(neighbour, depth - 1, reach_cost + 1, unit)
			connect_path(tile, neighbour)


func connect_path(source_tile: AbstractMapTile, destination_tile: AbstractMapTile) -> void:
	var source_key: String = _get_key(source_tile)
	var destination_key: String = _get_key(destination_tile)

	tile_path[destination_key] = source_key


func add_path_root(root_tile: AbstractMapTile) -> void:
	tile_path[_get_key(root_tile)] = ""


func _get_key(tile: AbstractMapTile) -> String:
	return str(tile.position.x) + "_" + str(tile.position.y)


func is_tile_reachable(destination_tile: AbstractMapTile) -> bool:
	var key: String = _get_key(destination_tile)
	return tile_path.has(key)


func get_path_to_tile(destination_tile: AbstractMapTile) -> Array[String]:
	var path: Array[String] = []
	var key: String = _get_key(destination_tile)

	while key != "":
		path.append(key)
		if not tile_path.has(key):
			return []
		key = tile_path[key]

	return path


func _scout_tile(tile: AbstractMapTile, side: String, team: int) -> void:
	var key: String = _get_key(tile)
	if tile.has_enemy_unit(side, team):
		if not enemy_units.has(key):
			enemy_units[key] = tile
	elif tile.has_friendly_unit(side):
		if not own_units.has(key):
			own_units[key] = tile
	elif tile.has_enemy_building(side, team):
		if not enemy_buildings.has(key):
			enemy_buildings[key] = tile
	elif tile.has_friendly_building(side):
		if not own_buildings.has(key):
			own_buildings[key] = tile
	elif tile.has_allied_unit(team):
		if not allied_units.has(key):
			allied_units[key] = tile
	elif tile.has_allied_building(team):
		if not allied_buildings.has(key):
			allied_buildings[key] = tile
