class_name TetherOutcome
extends BaseStoryOutcome


var who: Array[int]
var length: int


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile2(who[0], who[1])

	if not tile.unit.is_present():
		return

	tile.unit.tile.tether_point.x = who[0]
	tile.unit.tile.tether_point.y = who[1]
	tile.unit.tile.tether_length = length


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = details['who']
	length = details['length']
