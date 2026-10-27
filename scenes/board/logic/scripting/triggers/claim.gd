class_name ClaimTrigger
extends BaseScriptingTrigger


var amount: int = 1
var list: Array[Array] = []
var player_id: int = -1
var player_side: String = ""


func _init() -> void:
	observed_event_type = ['building_captured']


func _observe(event: BaseAILogicEvent) -> void:
	if _is_watched_building(event.building):
		var side: String = event.new_side

		if player_id != -1:
			side = board.state.get_player_side_by_id(player_id)
		if player_side != "":
			side = player_side

		if _count_buildings_for_side(side) >= amount:
			execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'building' : event.building,
		'new_side' : event.new_side,
		'old_side' : event.old_side
	}


func ingest_details(details: Dictionary[String, Variant]) -> void:
	list = Dict.arr_arr(details['list'])
	if details.has('player'):
		player_id = details['player']
	if details.has('player_side'):
		player_side = details['player_side']
	if details.has('amount'):
		amount = details['amount']


func _is_watched_building(building: BaseBuilding) -> bool:
	for position: Array[int] in list:
		if building == board.map.model.get_tile2(position[0], position[1]).building.tile:
			return true
	return false


func _count_buildings_for_side(side: Variant) -> int:
	var count: int = 0
	var building: BaseBuilding

	if not side is Array:
		side = [side]

	for position: Array[int] in list:
		building = board.map.model.get_tile2(position[0], position[1]).building.tile
		if building != null:
			for s: String in side:
				if building.side == s:
					count += 1

	return count
