class_name ActivateHeroOutcome
extends BaseStoryOutcome


var who: Vector2i


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(who)
	board.state.auto_set_hero(tile.unit.tile)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = Vector2i(details['who'][0], details['who'][1])
