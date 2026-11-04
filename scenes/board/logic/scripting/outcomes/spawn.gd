class_name SpawnOutcome
extends BaseStoryOutcome


var where: Vector2i
var template_name: String = ""
var side: String
var rotation: int = 0
var hp: int = 0
var sound: bool = true
var promote: bool = false


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(where)
	tile.unit.clear()

	var new_unit: BaseUnit = board.map.builder.force_place_unit(where, template_name, rotation, side)
	new_unit.team = board.state.get_player_team(side)
	new_unit.replenish_moves()

	if hp > 0:
		new_unit.set_hp(hp)

	if sound:
		new_unit.sfx_effect("spawn")

	if promote:
		new_unit.level_up()


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	where = Vector2i(details['where'][0], details['where'][1])
	template_name = details['template']
	side = details['side']
	if details.has('rotation'):
		rotation = details['rotation']
	if details.has('hp'):
		hp = details['hp']
	if details.has('sound'):
		sound = details['sound']
	if details.has('promote'):
		promote = details['promote']
