class_name SavesManagerClass
extends Node


const AUTOSAVE_ID: int = 0
const LIST_FILE_PATH: String = "user://saves.json"
const SAVE_PATH: String = "user://save"
const SAVE_EXTENSION: String = ".tofsave.json"

var filesystem: FilesystemManager = FilesystemManager.new()

var autosave: Array[Dictionary] = [{}, {}, {}]
var saves: Array[Dictionary] = []


func _ready() -> void:
	load_saves_from_file()


func add_new_save(map_name: String, map_label: String, turn_no: int, save_data: Dictionary[String, Variant]) -> void:
	var new_save_id: int = saves.size() + 3
	saves.append({
		"map": map_name,
		"label": map_label,
		"turn": turn_no,
		"save_id": new_save_id,
		"created_at": Time.get_datetime_dict_from_system()
	})

	save_list_to_file()
	store_save_data(str(new_save_id), save_data)


func overwrite_save(map_name: String, map_label: String, turn_no: int, save_data: Dictionary[String, Variant], save_id: int) -> void:
	saves[save_id - 3] = {
		"map": map_name,
		"label": map_label,
		"turn": turn_no,
		"save_id": save_id,
		"created_at": Time.get_datetime_dict_from_system()
	}

	save_list_to_file()
	store_save_data(str(save_id), save_data)


func write_autosave(map_name: String, map_label: String, turn_no: int, save_data: Dictionary[String, Variant]) -> void:
	autosave[2] = autosave[1]
	if not autosave[2].is_empty():
		autosave[2]["save_id"] = 2
		_move_save_file(1, 2)
	autosave[1] = autosave[0]
	if not autosave[1].is_empty():
		autosave[1]["save_id"] = 1
		_move_save_file(0, 1)
	autosave[0] = {
		"map": map_name,
		"label": map_label,
		"turn": turn_no,
		"save_id": 0,
		"created_at": Time.get_datetime_dict_from_system()
	}

	save_list_to_file()
	store_save_data("0", save_data)


func save_list_to_file() -> void:
	var save_data: Dictionary[String, Variant] = {
		"autosave": autosave,
		"saves": saves
	}
	filesystem.write_data_as_json_to_file(LIST_FILE_PATH, save_data)


func load_saves_from_file() -> void:
	var save_data: Dictionary[String, Variant] = filesystem.read_json_from_file(LIST_FILE_PATH)
	if save_data.has("saves"):
		saves = Dict.arr_dict(save_data["saves"])
	if save_data.has("autosave"):
		if save_data["autosave"] is Dictionary:
			save_data["autosave"] = [save_data["autosave"], {}, {}]
			autosave = Dict.arr_dict(save_data["autosave"])
			_migrate_saves()
			save_list_to_file()
		autosave = Dict.arr_dict(save_data["autosave"])


func get_entries_page(page_number: int, page_size: int) -> Array[Dictionary]:
	var pages_count: int = get_pages_count(page_size)

	if page_number >= pages_count:
		return []

	var index_start: int = page_number * page_size
	var index_end: int = index_start + page_size

	var entries_list: Array[Dictionary] = []

	for autosave_entry: Dictionary in autosave:
		if not autosave_entry.is_empty():
			entries_list.append(autosave_entry)

	if saves.size() > 0:
		var saves_copy: Array[Dictionary] = saves.duplicate()
		saves_copy.reverse()
		for entry: Dictionary in saves_copy:
			entries_list.append(entry)

	var entries_count: int = entries_list.size()
	if index_end > entries_count:
		index_end = entries_count

	var index: int = index_start
	var output: Array[Dictionary] = []

	while index < index_end:
		output.append(entries_list[index])
		index += 1

	return output


func get_pages_count(page_size: int) -> int:
	var total_saves_count: int = saves.size()
	for autosave_entry: Dictionary in autosave:
		if not autosave_entry.is_empty():
			total_saves_count += 1

	var last_page_overflow: int = total_saves_count % page_size
	@warning_ignore("integer_division")
	var pages_count: int = (total_saves_count - last_page_overflow) / page_size

	if last_page_overflow > 0:
		pages_count += 1

	return pages_count


func get_save_data(save_id: String) -> Dictionary:
	var filepath: String = get_save_path(save_id)
	return filesystem.read_json_from_file(filepath)


func store_save_data(save_id: String, save_data: Dictionary) -> void:
	filesystem.write_data_as_json_to_file(get_save_path(save_id), save_data)


func get_save_path(save_id: String) -> String:
	return SAVE_PATH + save_id + SAVE_EXTENSION


func get_map_details(save_id: int) -> Dictionary:
	return saves[save_id]


func compile_save_data(board: GameBoard) -> Dictionary[String, Variant]:
	var map_name: String
	var map_label: String

	if board.match_setup.map_name != null:
		map_name = board.match_setup.map_name
		map_label = board.match_setup.map_name

	if board.match_setup.campaign_name != null:
		var manifest: Dictionary = board.campaign.get_campaign(board.match_setup.campaign_name)
		var mission_details: Dictionary = manifest["missions"][board.match_setup.mission_no]
		map_label = tr(manifest["title"]) + " - " + tr(mission_details["title"])

	var save_data: Dictionary[String, Variant] = {
		"map_name": board.match_setup.map_name,
		"campaign_name": board.match_setup.campaign_name,
		"mission_no": board.match_setup.mission_no,
		"turn": board.state.turn,
		"active_player": board.state.current_player,
		"players": board.state.get_players_state_data(),
		"initial_setup": board.match_setup.stored_setup,
		"camera": board.map.camera.get_position_state(),
		"tiles": _compile_tiles_data(board),
		"triggers": board.scripting.get_save_data(),
		"objectives": board.ui.objectives.raw_text,
		"player_moved": board.state.has_player_moved,
		"turn_limit": board.match_setup.turn_limit,
		"time_limit": board.match_setup.time_limit
	}

	return {
		"map_name": map_name,
		"map_label": map_label,
		"turn_no": board.state.turn,
		"save_data": save_data
	}


func _compile_tiles_data(board: GameBoard) -> Dictionary[String, Variant]:
	var tiles_data: Dictionary[String, Variant] = {}
	var tile: AbstractMapTile

	for tile_key: String in board.map.model.tiles.keys():
		tile = board.map.model.tiles[tile_key]

		if tile.is_state_modified or tile.building.is_present() or tile.unit.is_present() or tile.damage.is_present():
			tiles_data[tile_key] = tile.get_dict()

	return tiles_data


func _move_save_file(source_id: int, destination_id: int) -> void:
	store_save_data(str(destination_id), get_save_data(str(source_id)))


func _migrate_saves() -> void:
	var saves_copy: Array[Dictionary] = saves.duplicate()
	saves_copy.reverse()
	for save: Dictionary in saves_copy:
		_move_save_file(save["save_id"], int(save["save_id"] + 2))
		save["save_id"] = int(save["save_id"] + 2)
	saves_copy.reverse()
	saves = saves_copy
