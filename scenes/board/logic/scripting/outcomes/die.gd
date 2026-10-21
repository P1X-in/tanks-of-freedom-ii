class_name DieOutcome
extends BaseStoryOutcome


var who: Vector2i


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(who)
	board.destroy_unit_on_tile(tile)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = Vector2i(details['who'][0], details['who'][1])
