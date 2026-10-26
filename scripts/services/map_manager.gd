class_name GlobalMapManager
extends Node

const MAX_MAP_SIZE: int = 40
const LIST_FILE_PATH: String = "user://known_maps_list.json"
const ONLINE_FILE_PATH: String = "user://online_maps_list.json"
const MAP_PATH: String = "user://"
const BUNDLED_MAP_PATH: String = "res://assets/maps/skirmish"
const SPECIAL_MAP_PATH: String = "res://assets/maps/special"
const MAP_EXTENSION: String = ".tofmap.json"
const ONLINE_MAP_EXTENSION: String = ".tofmap.online.json"

const LIST_STOCK: String = "stock"
const LIST_CUSTOM: String = "custom"
const LIST_DOWNLOADED: String = "downloaded"

var filesystem: FilesystemManager = preload("res://scripts/services/filesystem.gd").new()

var maps: Dictionary[String, Dictionary] = {}
var skirmish: Dictionary[String, Dictionary] = {}
var special: Dictionary[String, Dictionary] = {}
var online: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	_load_bundled_maps()
	load_list_from_file()


func add_map_to_list(map_name: String) -> void:
	maps[map_name] = {
		"name" : map_name,
		"online_id" : "",
		"verified" : false
	}
	save_list_to_file()


func add_online_map_to_list(map_name: String, code: String) -> void:
	online[code] = {
		"name" : map_name,
		"online_id" : code
	}
	save_list_to_file()


func verify_map(map_name: String, verified: bool) -> void:
	if maps.has(map_name):
		maps[map_name]["verified"] = verified
		save_list_to_file()


func is_verified(map_name: String) -> bool:
	if maps.has(map_name):
		if maps[map_name].has("verified"):
			return maps[map_name]["verified"]
	return false


func save_list_to_file() -> void:
	filesystem.write_data_as_json_to_file(LIST_FILE_PATH, maps)
	filesystem.write_data_as_json_to_file(ONLINE_FILE_PATH, online)


func load_list_from_file() -> void:
	var loaded_maps: Dictionary = filesystem.read_json_from_file(LIST_FILE_PATH)
	for map_name: String in loaded_maps:
		maps[map_name] = loaded_maps[map_name]

	loaded_maps = filesystem.read_json_from_file(ONLINE_FILE_PATH)
	for map_name: String in loaded_maps:
		online[map_name] = loaded_maps[map_name]


func _load_bundled_maps() -> void:
	_load_bundled_skirmish_maps()
	_load_bundled_special_maps()


func _load_bundled_skirmish_maps() -> void:
	var loaded_maps: Array[String] = _load_map_names_from_dir(BUNDLED_MAP_PATH)
	for map_name: String in loaded_maps:
		skirmish[map_name] = {
			"name" : map_name,
			"online_id" : null
		}


func _load_bundled_special_maps() -> void:
	var loaded_maps: Array[String] = _load_map_names_from_dir(SPECIAL_MAP_PATH)
	for map_name: String in loaded_maps:
		special[map_name] = {
			"name" : map_name,
			"online_id" : null
		}


func _load_map_names_from_dir(dir_path: String) -> Array[String]:
	var names: Array[String] = []

	if filesystem.dir_exists(dir_path):
		var file_list: Array[String] = filesystem.dir_list(dir_path, true)

		for file_name: String in file_list:
			if file_name.ends_with(MAP_EXTENSION):
				names.append(file_name.replace(MAP_EXTENSION, ""))

	return names


func get_maps_page(list: String, page_number: int, page_size: int) -> Array:
	var pages_count: int = get_pages_count(list, page_size)

	if page_number >= pages_count:
		return []

	var index_start: int = page_number * page_size
	var index_end: int = index_start + page_size

	var map_key_list: Array[String] = []
	if list == LIST_STOCK:
		map_key_list = skirmish.keys()
	elif list == LIST_CUSTOM:
		map_key_list = maps.keys()
	elif list == LIST_DOWNLOADED:
		map_key_list = online.keys()

	map_key_list.sort()

	var maps_count: int = map_key_list.size()
	if index_end > maps_count:
		index_end = maps_count

	var index: int = index_start
	var output: Array[String] = []

	while index < index_end:
		output.append(map_key_list[index])
		index += 1

	return output


func get_pages_count(list: String, page_size: int) -> int:
	var total_map_count: int = 0
	if list == LIST_STOCK:
		total_map_count = skirmish.size()
	elif list == LIST_CUSTOM:
		total_map_count = maps.size()
	elif list == LIST_DOWNLOADED:
		total_map_count = online.size()

	var last_page_overflow: int = total_map_count % page_size
	@warning_ignore("integer_division")
	var pages_count: int = (total_map_count - last_page_overflow) / page_size

	if last_page_overflow > 0:
		pages_count += 1

	return pages_count


func map_exists(map_name: String) -> bool:
	if is_reserved_name(map_name):
		return true
	var filepath: String = _get_user_map_path(map_name)
	return filesystem.file_exists(filepath)


func get_map_data(map_name: String) -> Dictionary[String, Variant]:
	var filepath: String = get_map_path(map_name)
	return filesystem.read_json_from_file(filepath)


func save_map_to_file(filename: String, content: Dictionary[String, Variant]) -> void:
	var filepath: String = _get_user_map_path(filename)
	filesystem.write_data_as_json_to_file(filepath, content)


func save_online_to_file(code: String, content: Dictionary[String, Variant]) -> void:
	var filepath: String = _get_online_map_path(code)
	filesystem.write_data_as_json_to_file(filepath, content)


func get_map_path(map_name: String) -> String:
	if _is_bundled(map_name):
		return BUNDLED_MAP_PATH + "/" + map_name + MAP_EXTENSION
	elif _is_special(map_name):
		return SPECIAL_MAP_PATH + "/" + map_name + MAP_EXTENSION
	elif _is_online(map_name):
		return _get_online_map_path(map_name)
	else:
		return _get_user_map_path(map_name)


func _get_user_map_path(map_name: String) -> String:
	return MAP_PATH + map_name + MAP_EXTENSION


func _get_online_map_path(map_code: String) -> String:
	return MAP_PATH + map_code + ONLINE_MAP_EXTENSION


func get_map_details(map_key: String) -> Dictionary[String, Variant]:
	var details: Dictionary[String, Variant]
	if _is_bundled(map_key):
		details = Dict.map_variant(skirmish[map_key])
	elif _is_special(map_key):
		details = Dict.map_variant(special[map_key])
	elif _is_online(map_key):
		details = Dict.map_variant(online[map_key])
	else:
		details = Dict.map_variant(maps[map_key])

	if not details.has("online_id") or details["online_id"] == null:
		details["online_id"] = ""

	return details


func _is_bundled(map_name: String) -> bool:
	return skirmish.has(map_name)


func _is_special(map_name: String) -> bool:
	return special.has(map_name)


func _is_online(map_name: String) -> bool:
	return online.has(map_name)


func _is_custom(map_name: String) -> bool:
	if is_reserved_name(map_name):
		return false
	return maps.has(map_name)


func is_reserved_name(map_name: String) -> bool:
	return _is_bundled(map_name) or _is_special(map_name) or _is_online(map_name)
