class_name CollateralManager


const COLLATERAL_CHANCE: float = 0.5

var board: GameBoard = null

func _init(board_object: GameBoard) -> void:
	board = board_object


func damage_tile(tile: AbstractMapTile) -> Array[Variant]:
	if tile.damage.is_present() or tile.terrain.is_present() or tile.ground.tile.unit_can_fly:
		return []

	var angles: Array[int] = [0, 90, 180, 270]
	var damage_templates: Array[String] = [
		board.map.templates.DECO_GROUND_DMG_1,
		board.map.templates.DECO_GROUND_DMG_2,
		board.map.templates.DECO_GROUND_DMG_5,
		board.map.templates.DECO_GROUND_DMG_6,
	]

	if tile.decoration.is_present():
		tile.decoration.clear()

	var random_angle: int = angles[randi() % angles.size()]
	var random_template: String = damage_templates[randi() % damage_templates.size()]
	apply_tile_damage(tile.position, random_template, random_angle)

	return [tile.position, random_template, random_angle]


func apply_tile_damage(tile_position: Vector2i, template: String, angle: int) -> void:
	board.map.builder.place_damage(tile_position, template, angle)
	board.map.model.get_tile(tile_position).is_state_modified = true


func generate_collateral(tile: AbstractMapTile) -> Array[Vector2i]:
	var summary: Array[Vector2i] = []

	for neighbour: AbstractMapTile in tile.neighbours.values():
		if randf() <= COLLATERAL_CHANCE:
			if damage_terrain(neighbour):
				summary.append(neighbour.position)

	return summary


func damage_terrain(tile: AbstractMapTile) -> bool:
	if not tile.terrain.is_present():
		return false

	if not tile.terrain.tile.is_damageable():
		return false

	var next_damage_stage_template: String = tile.terrain.tile.next_damage_stage_template
	var rotation: Vector3 = tile.terrain.tile.get_rotation_degrees()

	tile.terrain.clear()
	board.map.builder.place_terrain(tile.position, next_damage_stage_template, int(rotation.y))
	tile.terrain.tile.show_explosion()
	tile.is_state_modified = true

	return true
