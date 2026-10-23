class_name AbstractMapModel

const SIZE: int = 40


var tiles: Dictionary[String, AbstractMapTile] = {}
var scripts: Dictionary[String, Dictionary] = {
	"stories" : {},
	"triggers" : {}
}
var metadata: Dictionary[String, Variant] = {}


func _init() -> void:
	for x: int in range(SIZE):
		for y: int in range(SIZE):
			tiles[str(x) + "_" + str(y)] = AbstractMapTile.new(x, y)
	connect_neightbours()


func wipe_metadata() -> void:
	metadata.clear()


func wipe_scripts() -> void:
	scripts["stories"].clear()
	scripts["triggers"].clear()


func get_tile(position: Vector2i) -> AbstractMapTile:
	var key: String = str(position.x) + "_" + str(position.y)
	if tiles.has(key):
		return tiles[key]
	return null

func get_tile2(x: int, y: int) -> AbstractMapTile:
	# Dirty solution
	return tiles[str(int(x)) + "_" + str(int(y))]


func get_dict() -> Dictionary[String, Variant]:
	var tiles_dict: Dictionary[String, Variant] = {}
	for i: String in tiles.keys():
		if tiles[i].has_content():
			tiles_dict[i] = tiles[i].get_dict()

	return {
		"metadata" : metadata,
		"tiles" : tiles_dict,
		"scripts" : scripts
	}


func connect_neightbours() -> void:
	var tile: AbstractMapTile

	for x: int in range(SIZE):
		for y: int in range(SIZE):

			tile = get_tile2(x, y)

			if x > 0:
				tile.add_neighbour(tile.WEST, get_tile2(x-1, y))

			if x < SIZE - 1:
				tile.add_neighbour(tile.EAST, get_tile2(x+1, y))

			if y > 0:
				tile.add_neighbour(tile.NORTH, get_tile2(x, y-1))

			if y < SIZE - 1:
				tile.add_neighbour(tile.SOUTH, get_tile2(x, y+1))


func get_player_units(side: String) -> Array[BaseUnit]:
	var units: Array[BaseUnit] = []
	for i: String in tiles.keys():
		if tiles[i].has_friendly_unit(side):
			units.append(tiles[i].unit.tile)

	return units


func get_all_units_tiles() -> Array[AbstractMapTile]:
	var units_tiles: Array[AbstractMapTile] = []
	for i: String in tiles.keys():
		if tiles[i].unit.is_present():
			units_tiles.append(tiles[i])

	return units_tiles


func get_player_buildings(side: String) -> Array[BaseBuilding]:
	var buildings: Array[BaseBuilding] = []
	for i: String in tiles.keys():
		if tiles[i].has_friendly_building(side):
			buildings.append(tiles[i].building.tile)

	return buildings


func get_player_units_tiles(side: String) -> Array[AbstractMapTile]:
	var units: Array[AbstractMapTile] = []
	for i: String in tiles.keys():
		if tiles[i].has_friendly_unit(side):
			units.append(tiles[i])

	return units


func get_player_buildings_tiles(side: String) -> Array[AbstractMapTile]:
	var buildings: Array[AbstractMapTile] = []
	for i: String in tiles.keys():
		if tiles[i].has_friendly_building(side):
			buildings.append(tiles[i])

	return buildings


func get_enemy_units_tiles(side: String, team: int = 0) -> Array[AbstractMapTile]:
	var units: Array[AbstractMapTile] = []
	for i: String in tiles.keys():
		if tiles[i].has_enemy_unit(side, team):
			units.append(tiles[i])

	return units


func get_enemy_buildings_tiles(side: String, team: int = 0) -> Array[AbstractMapTile]:
	var buildings: Array[AbstractMapTile] = []
	for i: String in tiles.keys():
		if tiles[i].has_enemy_building(side, team):
			buildings.append(tiles[i])

	return buildings


func ingest_scripts(incoming_scripts: Dictionary[String, Dictionary]) ->void :
	if incoming_scripts == null or incoming_scripts.is_empty():
		return

	scripts = incoming_scripts


func get_player_bunker_position(side: String) -> Vector2i:
	for i: String in tiles.keys():
		if tiles[i].has_friendly_hq(side):
			return tiles[i].position

	return Vector2i(-1, -1)

func get_player_bunkers(side: String) -> Array[HQBuilding]:
	var bunkers: Array[HQBuilding] = []

	for i: String in tiles.keys():
		if tiles[i].has_friendly_hq(side):
			bunkers.append(tiles[i])

	return bunkers


func get_player_hero_position(side: String) -> Vector2i:
	for i: String in tiles.keys():
		if tiles[i].has_friendly_hero(side):
			return tiles[i].position

	return Vector2i(-1, -1)


func get_player_heroes(side: String) -> Array[HeroUnit]:
	var heroes: Array[HeroUnit] = []

	for i: String in tiles.keys():
		if tiles[i].has_friendly_hero(side):
			heroes.append(tiles[i].unit.tile)

	return heroes


func get_unit_position(unit: BaseUnit) -> Array[int]:
	if unit == null:
		return []

	for i: String in tiles.keys():
		if tiles[i].unit.tile == unit:
			return [tiles[i].position.x, tiles[i].position.y]

	return []


func wipe_all_units() -> void:
	for i: String in tiles.keys():
		if tiles[i].unit.is_present():
			tiles[i].unit.clear()
