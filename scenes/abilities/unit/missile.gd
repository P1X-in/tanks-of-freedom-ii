class_name MissileUnitAbility
extends ActiveUnitAbility


const TWEEN_TIME: float = 0.5

@export var damage: int = 10
@export var min_level: int = 0
@export var max_level: int = 3


func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)

	if tile.unit.is_present():
		tile.unit.tile.receive_damage(damage)
	source.sfx_effect("attack")

	board.smoke_a_tile(active_source_tile)
	board.lob_projectile(active_source_tile, tile, TWEEN_TIME)
	await get_tree().create_timer(TWEEN_TIME).timeout

	source.sfx_effect("hit")
	if tile.unit.is_present():
		if not tile.unit.tile.is_alive():
			var unit_id: int = tile.unit.tile.get_instance_id()
			var unit_type: String = tile.unit.tile.template_name
			var unit_side: String = tile.unit.tile.side
			board.events.emit_unit_destroyed(source, unit_id, unit_type, unit_side)
			board.destroy_unit_on_tile(tile)

	board.explode_a_tile(tile)
	source.activate_all_cooldowns(board)
	board.refresh_tile_selection()


func _is_visible(_board: GameBoard = null) -> bool:
	if source == null:
		return false

	return source.level >= min_level and source.level <= max_level


func is_tile_applicable(tile: AbstractMapTile, source_tile: AbstractMapTile) -> bool:
	return tile.has_enemy_unit(source.side, source.team) and not tile.is_neighbour(source_tile)
