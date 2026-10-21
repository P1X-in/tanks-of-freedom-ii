class_name SideOutcome
extends BaseStoryOutcome


var who: Vector2i
var side: String


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(who)

	if tile.unit.is_present():
		if tile.unit.tile.is_hero():
			board.state.clear_hero_for_side(tile.unit.tile.side, tile.unit.tile)
			board.state.add_hero_for_side(side, tile.unit.tile)

		board.map.builder.set_unit_side(who, side)
		tile.unit.tile.sfx_effect("spawn")


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = Vector2(details['who'][0], details['who'][1])
	side = details['side']
