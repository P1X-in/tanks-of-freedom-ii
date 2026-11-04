class_name CaptainBrain
extends HeroBrain


func _gather_ability_actions(entity_tile: AbstractMapTile, ap: int, _board: GameBoard) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile
	var ability: ActiveHeroUnitAbility = unit.active_abilities[0]

	if not unit.has_moves():
		return []
	if ability.ap_cost > ap or ability.is_on_cooldown():
		return []

	var path: Array[String]
	var actions: Array[AbstractAIAction] = []
	var action: AbstractAIAction
	var action_value: int
	var tiles_visited: Array[AbstractMapTile] = []
	var target_tile: AbstractMapTile
	var unit_range: int = unit.get_move()

	if unit_range > ap:
		unit_range = ap


	for friendly_unit_tile: String in pathfinder.own_units:
		target_tile = pathfinder.own_units[friendly_unit_tile]

		if target_tile.unit.tile == self:
			continue

		for neighbour: AbstractMapTile in target_tile.neighbours.values():
			if tiles_visited.has(neighbour):
				continue
			tiles_visited.append(neighbour)
			if not neighbour.can_acommodate_unit(unit):
				continue
			path = pathfinder.get_path_to_tile(neighbour)
			if path.size() - 1 < unit_range:
				action_value = _calculate_supply_value(unit, neighbour)
				if action_value >= 100:
					action = _move_action(entity_tile, path, unit_range - 1)
					action.value = action_value
					actions.append(action)

	action_value = _calculate_supply_value(unit, entity_tile)
	if action_value >= 100:
		action = _ability_action(ability, entity_tile)
		ability.active_source_tile = entity_tile
		action.delay = 0.5
		action.value = action_value
		actions.append(action)

	return actions


func _calculate_supply_value(source: BaseUnit, target_tile: AbstractMapTile) -> int:
	var final_value: int = 0

	for tile: AbstractMapTile in target_tile.neighbours.values():
		if tile.has_friendly_unit(source.side):
			if tile.unit.tile != self:
				if tile.unit.tile.hp < tile.unit.tile.max_hp:
					final_value += (tile.unit.tile.max_hp - tile.unit.tile.hp) * 5
					final_value += tile.unit.tile.get_value()

	return final_value
