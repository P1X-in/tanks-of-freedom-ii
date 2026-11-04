class_name BanOutcome
extends BaseStoryOutcome


var ability_id: int
var where: Array[int]
var ban: bool


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile2(where[0], where[1])

	for ability: UnitAbility in tile.building.tile.abilities:
		if ability.index == ability_id:
			ability.disabled = ban


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	ability_id = details['ability_id']
	where = Dict.arr_int(details['where'])
	ban = details['ban']
