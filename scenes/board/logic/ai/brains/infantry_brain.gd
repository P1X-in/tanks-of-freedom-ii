class_name InfantryBrain
extends AbstractAIUnitBrain


func _gather_ability_actions(entity_tile: AbstractMapTile, ap: int, board: GameBoard) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile

	if not unit.has_moves():
		return []

	if not unit.has_active_ability():
		return []

	var actions: Array[AbstractAIAction] = []
	var action: AbstractAIAction
	var tiles_in_range: Array[AbstractMapTile] = []
	var targets_in_range: Array[AbstractMapTile] = []

	var target_tile: AbstractMapTile
	var path: Array[String]
	var interaction_tiles: Array[AbstractMapTile]
	var unit_range: int = unit.get_move()

	if unit_range > ap:
		unit_range = ap

	for ability: UnitAbility in unit.active_abilities:
		if ability.is_visible() and ability.get_cost() <= ap and not ability.is_on_cooldown():
			targets_in_range = []

			tiles_in_range = board.ability_markers.get_all_tiles_in_ability_range(ability, entity_tile)

			for tile: AbstractMapTile in tiles_in_range:
				if ability.is_tile_applicable(tile, entity_tile):
					targets_in_range.append(tile)

			for target: AbstractMapTile in targets_in_range:
				action = _ability_action(ability, target)
				ability.active_source_tile = entity_tile
				action.delay = 0.5
				action.value = target.unit.tile.unit_value + 50
				actions.append(action)

			for enemy_unit_tile: String in pathfinder.enemy_units:
				target_tile = pathfinder.enemy_units[enemy_unit_tile]

				if targets_in_range.has(target_tile):
					continue

				if not unit.can_attack(target_tile.unit.tile):
					continue

				path = pathfinder.get_path_to_tile(target_tile)

				if path.size() - 1 > unit_range:
					action = _approach_action(entity_tile, path, unit_range - 1)
					if action != null:
						action.value = target_tile.unit.tile.get_value() - 20
						actions.append(action)
				else:
					interaction_tiles = _get_interaction_tiles(target_tile, entity_tile)

					for interaction_tile: AbstractMapTile in interaction_tiles:
						path = pathfinder.get_path_to_tile(interaction_tile)

						if path.size() - 1 > unit_range - 1:
							action = _approach_action(entity_tile, path, unit_range - 1)
							if action != null:
								action.value = target_tile.unit.tile.get_value() - 20
								actions.append(action)
						else:
							action = _approach_action(entity_tile, path, path.size() - 1)
							if action != null:
								action.value = target_tile.unit.tile.get_value() - path.size()
								actions.append(action)

	return actions
