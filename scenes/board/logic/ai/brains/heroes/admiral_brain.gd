class_name AdmiralBrain
extends HeroBrain


func _gather_ability_actions(entity_tile: AbstractMapTile, ap: int, board: GameBoard) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile
	var ability: ActiveHeroUnitAbility = unit.active_abilities[0]

	if not unit.has_moves():
		return []
	if ability.ap_cost > ap or ability.is_on_cooldown():
		return []

	var approach_target_tile: AbstractMapTile
	var path: Array[String]
	var actions: Array[AbstractAIAction] = []
	var action: AbstractAIAction
	var tiles_in_range: Array[AbstractMapTile] = []
	var targets_in_range: Array[AbstractMapTile] = []
	var unit_range: int = unit.get_move()

	var approachable_targets: Array[AbstractMapTile] = []
	var target_search_range: int = 8

	if unit_range > ap:
		unit_range = ap

	for enemy_unit_tile: String in pathfinder.enemy_units:
		approach_target_tile = pathfinder.enemy_units[enemy_unit_tile]

		path = pathfinder.get_path_to_tile(approach_target_tile)

		if path.size() > 3 and path.size() <= target_search_range:
			approachable_targets.append(approach_target_tile)

	for enemy_unit_tile: AbstractMapTile in approachable_targets:
		path = pathfinder.get_path_to_tile(enemy_unit_tile)
		if path.size() - 1 > ability.ability_range:
			var steps_needed: int = path.size() - 1 - (ability.ability_range - 1)
			if steps_needed > unit_range - 1:
				steps_needed = unit_range - 1
			action = _approach_action(entity_tile, path, steps_needed)
			if action != null:
				action.value = _calculate_blast_value(unit, enemy_unit_tile)
				if action.value >= 40:
					actions.append(action)


	targets_in_range = []
	tiles_in_range = board.ability_markers.get_all_tiles_in_ability_range(ability, entity_tile)

	for tile: AbstractMapTile in tiles_in_range:
		if ability.is_tile_applicable(tile, entity_tile):
			targets_in_range.append(tile)

	for target_tile: AbstractMapTile in targets_in_range:
		action = _ability_action(ability, target_tile)
		ability.active_source_tile = entity_tile
		action.delay = 0.5
		action.value = _calculate_blast_value(unit, target_tile)
		if action.value >= 40:
			actions.append(action)

	return actions


func _calculate_blast_value(source: BaseUnit, target_tile: AbstractMapTile) -> int:
	var tiles_in_blast_area: Array[AbstractMapTile] = [target_tile]
	var final_value: int = 0

	tiles_in_blast_area += target_tile.neighbours.values()

	for tile: AbstractMapTile in tiles_in_blast_area:
		if tile.has_enemy_unit(source.side, source.team):
			final_value += tile.unit.tile.get_value()
			if tile.unit.tile.hp <= 5:
				final_value += 10
		if tile.has_friendly_unit(source.side) or tile.has_allied_unit(source.team):
			final_value -= tile.unit.tile.get_value()
			if tile.unit.tile.hp <= 5:
				final_value -= 10

	return final_value
