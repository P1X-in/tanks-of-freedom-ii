class_name AIActionsCollector


var brains: BrainsTemplates = BrainsTemplates.new()

var board: GameBoard


func _init(board_object: GameBoard) -> void:
	board = board_object


func select_best_action() -> AbstractAIAction:
	var actions: Array[AbstractAIAction] = await _gather_all_actions()

	if actions.size() > 0:
		actions = _sort_actions(actions)
		return actions[0]

	return null


func _gather_all_actions() -> Array[AbstractAIAction]:
	var side: String = board.state.get_current_side()
	var team: int = board.state.get_player_team(side)
	var ap: int = board.state.get_current_ap() - board.ai._reserved_ap

	#if OS.is_debug_build():
	#	print("Available AP: " + str(ap))

	if ap <= 0:
		return []

	var buildings: Array[AbstractMapTile] = board.map.model.get_player_buildings_tiles(side)
	var units: Array[AbstractMapTile] = board.map.model.get_player_units_tiles(side)

	#if OS.is_debug_build():
	#	print("Units: " + str(units.size()))
	#	print("Buildings: " + str(buildings.size()))

	var enemy_buildings: Array[AbstractMapTile] = board.map.model.get_enemy_buildings_tiles(side, team)
	var enemy_units: Array[AbstractMapTile] = board.map.model.get_enemy_units_tiles(side, team)

	var buildings_actions: Array[AbstractAIAction] = await _gather_building_actions(buildings, enemy_buildings, enemy_units, buildings, units, ap)

	var units_actions: Array[AbstractAIAction] = await _gather_unit_actions(units, enemy_buildings, enemy_units, buildings, units, ap)

	return buildings_actions + units_actions


func _gather_building_actions(buildings: Array[AbstractMapTile], enemy_buildings: Array[AbstractMapTile], enemy_units: Array[AbstractMapTile], own_buildings: Array[AbstractMapTile], own_units: Array[AbstractMapTile], ap: int) -> Array[AbstractAIAction]:
	var buildings_actions: Array[AbstractAIAction] = []
	var brain: AbstractAIBrain

	for building_tile: AbstractMapTile in buildings:
		brain = brains.get_brain_for_template(building_tile.building.tile.template_name)
		if brain == null:
			continue
		buildings_actions += brain.get_actions(building_tile, enemy_buildings, enemy_units, own_buildings, own_units, ap, board)
		await board.get_tree().create_timer(0.01).timeout

	return buildings_actions


func _gather_unit_actions(units: Array[AbstractMapTile], enemy_buildings: Array[AbstractMapTile], enemy_units: Array[AbstractMapTile], own_buildings: Array[AbstractMapTile], own_units: Array[AbstractMapTile], ap: int) -> Array[AbstractAIAction]:
	var units_actions: Array[AbstractAIAction] = []
	var brain: AbstractAIBrain

	for unit_tile: AbstractMapTile in units:
		if unit_tile.unit.tile.ai_paused:
			continue

		brain = brains.get_brain_for_unit(unit_tile.unit.tile)
		if brain == null:
			continue
		units_actions += brain.get_actions(unit_tile, enemy_buildings, enemy_units, own_buildings, own_units, ap, board)
		await board.get_tree().create_timer(0.01).timeout

	return units_actions


func _sort_actions(actions: Array[AbstractAIAction]) -> Array[AbstractAIAction]:
	actions.sort_custom(Callable(self, "_customComparison"))

	return actions


func _customComparison(a: AbstractAIAction, b: AbstractAIAction) -> bool:
	return a.value > b.value
