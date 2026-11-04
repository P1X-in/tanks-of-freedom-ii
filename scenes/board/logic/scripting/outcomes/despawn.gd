class_name DespawnOutcome
extends BaseStoryOutcome


var who: Vector2i = Vector2i(-1, -1)
var fields: Array[Dictionary] = []

func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile
	if who != Vector2i(-1, -1):
		tile = board.map.model.get_tile(who)
		if tile.unit.is_present():
			if tile.unit.tile.unit_class == "hero":
				board.state.clear_hero_for_side(tile.unit.tile.side, tile.unit.tile)
			tile.unit.clear()
			board.smoke_a_tile(tile)
	elif fields != null:
		var x_index: int
		var y_index: int
		for rectangle: Dictionary[String, int] in fields:
			x_index = rectangle["x1"]

			while x_index <= rectangle["x2"]:
				y_index = rectangle["y1"]
				while y_index <= rectangle["y2"]:
					tile = board.map.model.get_tile(Vector2i(x_index, y_index))
					if tile.unit.is_present():
						if tile.unit.tile.unit_class == "hero":
							board.state.clear_hero_for_side(tile.unit.tile.side, tile.unit.tile)
						tile.unit.clear()
						board.smoke_a_tile(tile)
					y_index += 1
				x_index += 1


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has("who"):
		who = Vector2i(details['who'][0], details['who'][1])
	if details.has("fields"):
		for field: Dictionary in details['fields']:
			fields.append(Dict.map_int(field))
