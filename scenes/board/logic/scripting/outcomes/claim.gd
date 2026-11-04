class_name ClaimOutcome
extends BaseStoryOutcome


var what: Vector2i
var side: String


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(what)

	board.map.builder.set_building_side(what, side, board.state.get_player_team(side))
	board.smoke_a_tile(tile)
	tile.building.tile.sfx_effect("capture")


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	what = Vector2i(details['what'][0], details['what'][1])
	side = details['side']
