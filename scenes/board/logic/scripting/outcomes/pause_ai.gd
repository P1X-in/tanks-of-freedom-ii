class_name PauseAIOutcome
extends BaseStoryOutcome


var who: Array[int]
var pause: bool


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile2(who[0], who[1])

	if not tile.unit.is_present():
		return

	if pause:
		tile.unit.tile.ai_paused = true
		tile.unit.tile.remove_moves()
	else:
		tile.unit.tile.ai_paused = false
		tile.unit.tile.replenish_moves()


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = details['who']
	pause = details['pause']
