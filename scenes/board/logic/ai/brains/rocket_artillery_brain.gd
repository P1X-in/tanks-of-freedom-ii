class_name RocketArtilleryBrain
extends AbstractAIUnitBrain


func _gather_ability_actions(entity_tile: AbstractMapTile, ap: int, board: GameBoard) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile

	if not unit.has_moves():
		return []


	var approach_target_tile: AbstractMapTile
	var path: Array[String]
	var actions: Array[AbstractAIAction] = []
	var action: AbstractAIAction
	var tiles_in_range: Array[AbstractMapTile] = []
	var targets_in_range: Array[AbstractMapTile] = []
	var unit_range: int = unit.get_move()

	if unit_range > ap:
		unit_range = ap

	var closest_enemy: int = 999

	for enemy_unit_tile: String in pathfinder.enemy_units:
		approach_target_tile = pathfinder.enemy_units[enemy_unit_tile]

		path = pathfinder.get_path_to_tile(approach_target_tile)

		if path.size() < closest_enemy:
			closest_enemy = path.size()

	if closest_enemy > 4:
		for enemy_unit_tile: String in pathfinder.enemy_units:
			approach_target_tile = pathfinder.enemy_units[enemy_unit_tile]
			path = pathfinder.get_path_to_tile(approach_target_tile)
			if path.size() - 1 > unit_range + 2:
				action = _approach_action(entity_tile, path, unit_range - 1)
				if action != null:
					action.value = approach_target_tile.unit.tile.unit_value - 20
					actions.append(action)

	for ability: UnitAbility in unit.active_abilities:
		if ability.is_visible() and ability.get_cost() <= ap and not ability.is_on_cooldown():
			targets_in_range = []

			tiles_in_range = board.ability_markers.get_all_tiles_in_ability_range(ability, entity_tile)

			for tile: AbstractMapTile in tiles_in_range:
				if ability.is_tile_applicable(tile, entity_tile):
					targets_in_range.append(tile)

			for target_tile: AbstractMapTile in targets_in_range:
				action = _ability_action(ability, target_tile)
				ability.active_source_tile = entity_tile
				action.delay = 0.5
				action.value = target_tile.unit.tile.unit_value
				actions.append(action)

	return actions
