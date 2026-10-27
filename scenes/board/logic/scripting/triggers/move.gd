class_name MoveTrigger
extends BaseScriptingTrigger


var fields: Array[Dictionary] = []
var player_id: int = -1
var player_side: String = ""
var unit_tag: String = ""
var excluded: Array[Dictionary] = []
var exclude_tags: Array[String] = []


func _init() -> void:
	observed_event_type = ['unit_moved']


func _observe(event: BaseAILogicEvent) -> void:
	if _is_watched_tile(event.finish):
		if is_excluded_vip(event.unit):
			return

		if player_id != -1:
			if player_id == board.state.get_player_id_by_side(event.unit.side):
				execute_outcome(event)
		elif player_side != "":
			if player_side == event.unit.side:
				execute_outcome(event)
		elif unit_tag != "":
			if event.unit.has_script_tag(unit_tag):
				execute_outcome(event)
		else:
			execute_outcome(event)

func execute_outcome(event: BaseAILogicEvent) -> void:
	super.execute_outcome(event)
	board.set_last_unit_move({})


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'field' : event.finish,
		'player_id' : board.state.get_player_id_by_side(event.unit.side),
		'side' : event.unit.side,
		'unit' : event.unit
	}


func set_vip(x: int, y: int) -> void:
	unit_tag = "move_" + str(x) + "_" + str(y)
	board.map.model.get_tile2(x, y).unit.tile.add_script_tag(unit_tag)


func exclude_vip(x: int, y: int) -> void:
	var new_tag: String = "exclude_move_" + str(x) + "_" + str(y)
	exclude_tags.append(new_tag)
	board.map.model.get_tile2(x, y).unit.tile.add_script_tag(new_tag)


func is_excluded_vip(unit: BaseUnit) -> bool:
	if exclude_tags.size() < 1:
		return false

	for excluded_tag: String in exclude_tags:
		if unit.has_script_tag(excluded_tag):
			return true

	return false


func ingest_details(details: Dictionary[String, Variant]) -> void:
	fields = Dict.arr_dict(details['fields'])
	for i: int in fields.size():
		fields[i] = Dict.map_int(fields[i])
	if details.has('player'):
		player_id = details['player']
	if details.has('player_side'):
		player_side = details['player_side']
	if details.has('unit'):
		set_vip(details['unit'][0], details['unit'][1])
	if details.has('unit_tag'):
		unit_tag = details['unit_tag']
	if details.has('excluded'):
		for unit: Array in details['excluded']:
			exclude_vip(unit[0], unit[1])


func _is_watched_tile(tile: AbstractMapTile) -> bool:
	for rectangle: Dictionary[String, int] in fields:
		if tile.position.x >= rectangle["x1"] and tile.position.x <= rectangle["x2"] and tile.position.y >= rectangle["y1"] and tile.position.y <= rectangle["y2"]:
			return true
	return false
