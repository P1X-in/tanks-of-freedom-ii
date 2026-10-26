class_name Minimap
extends Control

@onready var map_list_service: MapManager = $"/root/MapManager"
@onready var minimap: TileMap = $"minimap"


var grass_tiles: Array[String] = ["ground_grass"]
var snow_tiles: Array[String] = ["ground_snow"]
var sand_tiles: Array[String] = ["ground_sand", "frame_wheat"]
var concrete_tiles: Array[String] = ["ground_concrete"]
var river_tiles: Array[String] = [
	"ground_river1",
	"ground_river2",
	"ground_snow_river1",
	"ground_snow_river2",
	"ground_sand_river1",
	"ground_sand_river2",
	"ground_swamp",
	"ground_swamp2",
	"ground_swamp3",
]
var road_tiles: Array[String] = [
	"ground_road1",
	"ground_road2",
	"ground_road3",
	"ground_road4",
	"city_bridge",
	"ground_snow_road1",
	"ground_snow_road2",
	"ground_snow_road3",
	"ground_snow_road4",
	"ground_sand_road1",
	"ground_sand_road2",
	"ground_sand_road3",
	"ground_sand_road4",
	"bridge_plate",
	"bridge_legs",
	"bridge2_plate",
	"bridge2_legs",
	"ground_road_transition",
	"ground_road_transition2",
	"ground_road_transition3",
	"ground_road_transition4",
	"ground_snow_road_transition",
	"ground_snow_road_transition2",
	"ground_snow_road_transition3",
	"ground_snow_road_transition4",
	"ground_sand_road_transition",
	"ground_sand_road_transition2",
	"ground_sand_road_transition3",
	"ground_sand_road_transition4",
]
var dirt_road_tiles: Array[String] = [
	"ground_dirt_road1",
	"ground_dirt_road2",
	"ground_dirt_road3",
	"ground_dirt_road4",
	"city_bridge_wood",
	"bridge_stone",
	"bridge2_stone",
	"ground_mud",
	"deco_rail_straight",
	"deco_rail_straight2",
	"deco_rail_turn",
	"deco_rail_t",
	"deco_rail_cross",
	"deco_rail_end",
]
var city_tiles: Array[String] = [
	"city_building_big1",
	"city_building_big2",
	"city_building_big3",
	"city_building_big4",
	"city_building_big5",
	"city_building_medium1",
	"city_building_small1",
	"city_building_small2",
	"city_building_small3",
	"city_building_small4",
	"city_building_small5",
	"city_building_small6",
	"city_building_small10",
	"city_building_small11",
	"city_shop1",
	"city_shop2",
	"city_shop3",
	"city_farm1",
	"city_farm2",
	"deco_fountain",
	"deco_statue",
	"deco_statue_rat",
	"deco_statue_capsule",
	"damaged_statue",
	"damaged_statue_rat",
	"damaged_statue_capsule",
	"damaged_fountain",
	"damaged_building_small1",
	"damaged_building_small2",
	"damaged_building_small3",
	"damaged_building_small4",
	"damaged_building_small5",
	"damaged_building_small6",
	"damaged_building_small10",
	"damaged_building_small11",
	"damaged_building_medium1",
	"damaged_building_big1",
	"damaged_building_big2",
	"damaged_building_big3",
	"damaged_building_big4",
	"damaged_building_big5",
	"damaged_shop1",
	"damaged_shop2",
	"damaged_shop3",
	"damaged_farm1",
	"damaged_farm2",
	"destroyed_building_small1",
	"destroyed_building_small2",
	"destroyed_building_small3",
	"destroyed_building_small4",
	"destroyed_building_small5",
	"destroyed_building_small6",
	"destroyed_building_small10",
	"destroyed_building_small11",
	"destroyed_building_medium1",
	"destroyed_building_big1",
	"destroyed_building_big2",
	"destroyed_building_big3",
	"destroyed_building_big4",
	"destroyed_building_big5",
	"destroyed_shop1",
	"destroyed_shop2",
	"destroyed_shop3",
	"destroyed_farm1",
	"destroyed_farm2",
	"destroyed_statue",
	"destroyed_statue_rat",
	"destroyed_statue_capsule",
	"destroyed_fountain",
	"castle_wall_straight",
	"castle_wall_straight2",
	"castle_wall_corner",
	"castle_wall_cross",
	"castle_wall_t",
	"castle_wall_t2",
	"castle_wall_gate",
	"castle_wall_gate_closed",
	"brick_wall_straight",
	"brick_wall_straight2",
	"brick_wall_corner",
	"brick_wall_cross",
	"brick_wall_t",
	"brick_wall_t2",
	"brick_wall_gate",
	"brick_wall_gate_closed",
	"fence_wall_straight",
	"fence_wall_straight2",
	"fence_wall_corner",
	"fence_wall_cross",
	"fence_wall_t",
	"fence_wall_t2",
	"fence_wall_gate",
	"fence_wall_gate_closed",
	"futuristic_wall_straight",
	"futuristic_wall_straight2",
	"futuristic_wall_corner",
	"futuristic_wall_cross",
	"futuristic_wall_t",
	"futuristic_wall_t2",
	"futuristic_wall_gate",
	"futuristic_wall_gate_closed",
]
var mountain_tiles: Array[String] = [
	"nature_big_rocks1",
	"nature_big_rocks2",
	"nature_big_rocks3",
	"nature_big_rocks4",
]
var forest_tiles: Array[String] = [
	"nature_trees1",
	"nature_trees2",
	"nature_trees3",
	"nature_trees4",
	"nature_trees5",
	"nature_trees6",
	"nature_trees10",
	"nature_trees11",
	"nature_trees12",
	"nature_trees13",
	"nature_trees16",
	"nature_trees17",
	"nature_trees18",
]

var forest_autumn_tiles: Array[String] = [
	"nature_trees7",
	"nature_trees8",
	"nature_trees9",
	"nature_trees14",
	"nature_trees15",
]

var cacti_tiles: Array[String] = [
	"nature_sand_cacti1",
	"nature_sand_cacti2",
	"nature_sand_cacti3",
	"nature_sand_palms1",
	"nature_sand_palms2",
	"nature_sand_palms3",
	"nature_sand_palms4",
]

var dune_tiles: Array[String] = [
	"nature_sand_dunes1",
	"nature_sand_dunes2",
	"nature_sand_dunes3",
	"nature_sand_dunes4",
]


const TILE_BUILDING: int = 0
const TILE_CITY: int = 1
const TILE_CONCRETE: int = 2
const TILE_DIRT_ROAD: int = 3
const TILE_FOREST: int = 4
const TILE_GRASS: int = 5
const TILE_MOUNTAIN: int = 6
const TILE_RIVER: int = 7
const TILE_ROAD: int = 8
const TILE_WATER: int = 9
const TILE_SNOW: int = 10
const TILE_SAND: int = 11
const TILE_AUTUMN: int = 12
const TILE_DUNES: int = 13
const TILE_CACTI: int = 14


var cache: Dictionary[String, Dictionary] = {}


func fill_minimap(map_name: String) -> void:
	var map_data: Dictionary[String, Variant] = get_map_data(map_name)

	var key: String

	for y: int in range(map_list_service.MAX_MAP_SIZE):
		for x: int in range(map_list_service.MAX_MAP_SIZE):
			key = str(x) + "_" + str(y)
			if map_data.has("tiles") and map_data["tiles"].has(key):
				set_cell_from_data(x, y, Dict.map_variant(map_data["tiles"][key]))
			else:
				set_cell_from_data(x, y, {})


func get_map_data(map_name: String) -> Dictionary[String, Variant]:
	if cache.has(map_name):
		return cache[map_name]

	var map_data: Dictionary[String, Variant] = map_list_service.get_map_data(map_name)

	cache[map_name] = map_data

	return map_data


func remove_from_cache(map_name: String) -> void:
	if cache.has(map_name):
		cache.erase(map_name)


func set_cell_from_data(x: int, y: int, data: Dictionary[String, Variant]) -> void:
	if data == null or data.is_empty():
		set_cell(x, y, TILE_WATER)
		return

	if data["building"]["tile"] != null:
		set_cell(x, y, TILE_BUILDING)
		return

	if data["terrain"]["tile"] != null:
		if data["terrain"]["tile"] in city_tiles:
			set_cell(x, y, TILE_CITY)
			return

		if data["terrain"]["tile"] in mountain_tiles:
			set_cell(x, y, TILE_MOUNTAIN)
			return

		if data["terrain"]["tile"] in forest_tiles:
			set_cell(x, y, TILE_FOREST)
			return

		if data["terrain"]["tile"] in forest_autumn_tiles:
			set_cell(x, y, TILE_AUTUMN)
			return

		if data["terrain"]["tile"] in dune_tiles:
			set_cell(x, y, TILE_DUNES)
			return

		if data["terrain"]["tile"] in cacti_tiles:
			set_cell(x, y, TILE_CACTI)
			return

	if data["ground"]["tile"] != null:
		if data["ground"]["tile"] in dirt_road_tiles || (data["terrain"]["tile"] != null and data["terrain"]["tile"] in dirt_road_tiles):
			set_cell(x, y, TILE_DIRT_ROAD)
			return

		if data["ground"]["tile"] in road_tiles || (data["terrain"]["tile"] != null and data["terrain"]["tile"] in road_tiles):
			set_cell(x, y, TILE_ROAD)
			return

		if data["ground"]["tile"] in river_tiles:
			set_cell(x, y, TILE_RIVER)
			return

		if data["ground"]["tile"] in concrete_tiles:
			set_cell(x, y, TILE_CONCRETE)
			return

		if data["ground"]["tile"] in grass_tiles:
			set_cell(x, y, TILE_GRASS)
			return

		if data["ground"]["tile"] in snow_tiles:
			set_cell(x, y, TILE_SNOW)
			return

		if data["ground"]["tile"] in sand_tiles:
			set_cell(x, y, TILE_SAND)
			return

	#fallback for undefined tiles
	set_cell(x, y, TILE_WATER)


func set_cell(x: int, y: int, id: int) -> void:
	minimap.set_cell(0, Vector2i(x, y), id, Vector2i(0, 0))


func wipe() -> void:
	for y: int in range(map_list_service.MAX_MAP_SIZE):
		for x: int in range(map_list_service.MAX_MAP_SIZE):
			set_cell_from_data(x, y, {})
