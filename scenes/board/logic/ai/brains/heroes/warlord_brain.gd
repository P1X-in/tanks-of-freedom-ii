class_name WarlordBrain
extends HeroBrain


func _gather_ability_actions(entity_tile: AbstractMapTile, ap: int, _board: GameBoard) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile
	var ability: ActiveHeroUnitAbility = unit.active_abilities[0]

	if not unit.has_moves():
		return []
	if ability.ap_cost > ap or ability.is_on_cooldown():
		return []


	var actions: Array[AbstractAIAction] = []
	var target_tile: AbstractMapTile
	var action: AbstractAIAction
	var path: Array[String]
	var interaction_tiles: Array[AbstractMapTile]
	var unit_range: int = unit.get_move()

	if unit_range > ap:
		unit_range = ap

	for friendly_unit_tile: String in pathfinder.own_units:
		target_tile = pathfinder.own_units[friendly_unit_tile]

		if not ability.is_tile_applicable(target_tile, entity_tile):
			continue

		if entity_tile.is_neighbour(target_tile):
			action = _ability_action(ability, target_tile)
			action.delay = 0.5
			ability.active_source_tile = entity_tile
			action.value = target_tile.unit.tile.unit_value
			if target_tile.unit.tile.level == 0:
				action.value += target_tile.unit.tile.unit_value
			actions.append(action)
			continue

		path = pathfinder.get_path_to_tile(target_tile)

		if path.size() - 1 > unit_range:
			action = _approach_action(entity_tile, path, unit_range - 1)
			if action != null:
				action.value = target_tile.unit.tile.unit_value - 20
				if target_tile.unit.tile.level == 0:
					action.value += target_tile.unit.tile.unit_value
				actions.append(action)
		else:
			interaction_tiles = _get_interaction_tiles(target_tile, entity_tile)

			for interaction_tile: AbstractMapTile in interaction_tiles:
				path = pathfinder.get_path_to_tile(interaction_tile)

				if path.size() - 1 > unit_range - 1:
					action = _approach_action(entity_tile, path, unit_range - 1)
					if action != null:
						action.value = target_tile.unit.tile.unit_value - 10
						if target_tile.unit.tile.level == 0:
							action.value += target_tile.unit.tile.unit_value
						actions.append(action)
				else:
					action = _approach_action(entity_tile, path, path.size() - 1)
					if action != null:
						action.value = target_tile.unit.tile.unit_value - path.size()
						if target_tile.unit.tile.level == 0:
							action.value += target_tile.unit.tile.unit_value
						actions.append(action)

	return actions
