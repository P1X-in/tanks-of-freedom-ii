class_name AbstractAIUnitBrain
extends AbstractAIBrain


const EXPLORE_DISTANCE: int = 16
const EXTRA_EXPLORE_DISTANCE: int = 32

var pathfinder: AIPathfinder = AIPathfinder.new()
var counter_death_penalty: int = 20


func get_actions(entity_tile: AbstractMapTile, _enemy_buildings: Array[AbstractMapTile], _enemy_units: Array[AbstractMapTile], _own_buildings: Array[AbstractMapTile], _own_units: Array[AbstractMapTile], ap: int, board: GameBoard) -> Array[AbstractAIAction]:
	pathfinder.explore(entity_tile, EXPLORE_DISTANCE)
	var actions: Array[AbstractAIAction] = _gather_all_actions(entity_tile, ap, board)

	if actions.size() == 0 and entity_tile.unit.tile.perform_extra_lookup:
		pathfinder.explore(entity_tile, EXTRA_EXPLORE_DISTANCE)
		return _gather_all_actions(entity_tile, ap, board)
	return actions


func _gather_all_actions(entity_tile: AbstractMapTile, ap: int, board: GameBoard) -> Array[AbstractAIAction]:
	var actions: Array[AbstractAIAction] = []

	actions += _gather_attack_actions(entity_tile, ap)
	actions += _gather_ability_actions(entity_tile, ap, board)
	if entity_tile.unit.tile.can_capture:
		actions += _gather_capture_actions(entity_tile, ap)

	return actions


func _gather_attack_actions(entity_tile: AbstractMapTile, ap: int) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile

	if not unit.has_moves() or not unit.has_attacks():
		return []

	var actions: Array[AbstractAIAction] = []
	var target_tile: AbstractMapTile
	var action: AbstractAIAction
	var path: Array[String]
	var interaction_tiles: Array[AbstractMapTile]
	var unit_range: int = unit.get_move()

	if unit_range > ap:
		unit_range = ap


	for enemy_unit_tile: String in pathfinder.enemy_units:
		target_tile = pathfinder.enemy_units[enemy_unit_tile]
		if not unit.can_attack(target_tile.unit.tile):
			continue

		if target_tile.unit.tile.ai_paused:
			continue

		if entity_tile.is_neighbour(target_tile):
			action = _attack_action(entity_tile, null, target_tile, [])
			action.value += unit_range
			actions.append(action)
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
					action = _attack_action(entity_tile, interaction_tile, target_tile, path)
					if action != null:
						action.value -= path.size()
						actions.append(action)

	return actions


func _gather_capture_actions(entity_tile: AbstractMapTile, ap: int) -> Array[AbstractAIAction]:
	var unit: BaseUnit = entity_tile.unit.tile

	if not unit.has_moves():
		return []

	var actions: Array[AbstractAIAction] = []
	var target_tile: AbstractMapTile
	var action: AbstractAIAction
	var path: Array[String]
	var interaction_tiles: Array[AbstractMapTile]
	var unit_range: int = unit.get_move()

	if unit_range > ap:
		unit_range = ap

	for enemy_building_tile: String in pathfinder.enemy_buildings:
		target_tile = pathfinder.enemy_buildings[enemy_building_tile]

		if entity_tile.is_neighbour(target_tile):
			action = _capture_action(entity_tile, null, target_tile, [])
			action.value = target_tile.building.tile.capture_value - (unit.get_value() - 20)
			actions.append(action)
			continue

		path = pathfinder.get_path_to_tile(target_tile)

		if path.size() - 1 > unit_range:
			action = _approach_action(entity_tile, path, unit_range - 1)
			if action != null:
				action.value = 10
				actions.append(action)
		else:
			interaction_tiles = _get_interaction_tiles(target_tile, entity_tile)

			for interaction_tile: AbstractMapTile in interaction_tiles:
				path = pathfinder.get_path_to_tile(interaction_tile)

				if path.size() - 1 > unit_range - 1:
					action = _approach_action(entity_tile, path, unit_range - 1)
					if action != null:
						action.value = 10
						actions.append(action)
				else:
					action = _capture_action(entity_tile, interaction_tile, target_tile, path)
					if action != null:
						action.value = target_tile.building.tile.capture_value - (unit.get_value() - 20)
						action.value -= path.size()
						actions.append(action)

	return actions


func _gather_ability_actions(_entity_tile: AbstractMapTile, _ap: int, _board: GameBoard) -> Array[AbstractAIAction]:
	return []


func _attack_action(entity_tile: AbstractMapTile, interaction_tile: AbstractMapTile, target_tile: AbstractMapTile, path: Array[String]) -> AttackAction:
	if _is_beyond_tether(entity_tile.unit.tile, interaction_tile):
		return null

	var action: AttackAction = AttackAction.new(entity_tile, interaction_tile, target_tile, path.size())

	var value: int = target_tile.unit.tile.get_value()

	if entity_tile.unit.tile.can_kill(target_tile.unit.tile):
		value += 100
	else:
		if target_tile.unit.tile.can_retaliate(entity_tile.unit.tile):
			value -= 10
		if target_tile.unit.tile.can_retaliate(entity_tile.unit.tile) and target_tile.unit.tile.has_enough_power_to_kill(entity_tile.unit.tile):
			value -= counter_death_penalty

	action.value = value

	return action


func _capture_action(entity_tile: AbstractMapTile, interaction_tile: AbstractMapTile, target_tile: AbstractMapTile, path: Array[String]) -> CaptureAction:
	if _is_beyond_tether(entity_tile.unit.tile, interaction_tile):
		return null

	return CaptureAction.new(entity_tile, interaction_tile, target_tile, path.size())


func _ability_action(ability: UnitAbility, target: AbstractMapTile) -> UseAbilityAction:
	return UseAbilityAction.new(ability, target)


func _approach_action(entity_tile: AbstractMapTile, path: Array[String], unit_range: int) -> MoveAction:
	if unit_range < 1:
		return null

	var target_tile: AbstractMapTile = pathfinder.visited_tiles[path[path.size() - unit_range - 1]]

	if _is_beyond_tether(entity_tile.unit.tile, target_tile):
		return null

	if target_tile.can_acommodate_unit(entity_tile.unit.tile):
		return MoveAction.new(entity_tile, target_tile, unit_range)
	else:
		var nearby_path: Array[String]
		var nearby_tiles: Array[AbstractMapTile] = _get_interaction_tiles(target_tile, entity_tile)

		for nearby_tile: AbstractMapTile in nearby_tiles:
			nearby_path = pathfinder.get_path_to_tile(nearby_tile)
			if nearby_path.size() - 1 > unit_range:
				continue
			if nearby_tile.can_acommodate_unit(entity_tile.unit.tile):
				return MoveAction.new(entity_tile, nearby_tile, nearby_path.size())

	return null


func _move_action(entity_tile: AbstractMapTile, path: Array[String], unit_range: int) -> MoveAction:
	if unit_range < 1:
		return null

	var target_tile_index: int = path.size() - unit_range - 1
	if target_tile_index < 0:
		target_tile_index = 0
	var target_tile: AbstractMapTile = pathfinder.visited_tiles[path[target_tile_index]]

	if _is_beyond_tether(entity_tile.unit.tile, target_tile):
		return null

	if target_tile.can_acommodate_unit(entity_tile.unit.tile):
		return MoveAction.new(entity_tile, target_tile, unit_range)

	return null


func _get_interaction_tiles(tile: AbstractMapTile, source_tile: AbstractMapTile) -> Array[AbstractMapTile]:
	var tiles: Array[AbstractMapTile] = []
	for neighbour: String in tile.neighbours:
		if not tile.neighbours[neighbour].can_acommodate_unit(source_tile.unit.tile):
			continue
		if not pathfinder.is_tile_reachable(tile.neighbours[neighbour]):
			continue

		tiles.append(tile.neighbours[neighbour])

	return tiles


func _is_beyond_tether(unit: BaseUnit, target_tile: AbstractMapTile) -> bool:
	if unit.tether_length < 1 or target_tile == null:
		return false

	var anchor_distance: int = abs(unit.tether_point.x - target_tile.position.x) + abs(unit.tether_point.y - target_tile.position.y)

	if OS.is_debug_build():
		print(unit.tether_point, " ", target_tile.position, " ", anchor_distance, " ", unit.tether_length)

	return anchor_distance > unit.tether_length
