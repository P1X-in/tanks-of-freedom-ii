class_name LongRangeShellUnitAbility
extends ActiveUnitAbility

const TWEEN_TIME: float = 0.1

@export var damage: int = 10

func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)
	if tile.unit.is_present():
		tile.unit.tile.receive_damage(damage)
	source.sfx_effect("attack")

	board.shoot_projectile(active_source_tile, tile, TWEEN_TIME)
	await get_tree().create_timer(TWEEN_TIME).timeout

	if tile.unit.is_present():
		tile.unit.tile.sfx_effect("damage")
		if not tile.unit.tile.is_alive():
			var unit_id: int = tile.unit.tile.get_instance_id()
			var unit_type: String = tile.unit.tile.template_name
			var unit_side: String = tile.unit.tile.side
			board.events.emit_unit_destroyed(source, unit_id, unit_type, unit_side)
			board.destroy_unit_on_tile(tile)

	board.explode_a_tile(tile)
	board.refresh_tile_selection()


func is_tile_applicable(tile: AbstractMapTile, source_tile: AbstractMapTile) -> bool:
	return tile.has_enemy_unit(source.side, source.team) and source.can_attack(tile.unit.tile) and (tile.position.x == source_tile.position.x or tile.position.y == source_tile.position.y)
