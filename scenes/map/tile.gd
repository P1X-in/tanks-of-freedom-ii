class_name AbstractMapTile

var settings: GameSettings

const EAST: String = "e"
const WEST: String = "w"
const NORTH: String = "n"
const SOUTH: String = "s"

var position: Vector2i = Vector2i(0, 0)

var ground: AbstractMapTileFragment = AbstractMapTileFragment.new()
var frame: AbstractMapTileFragment = AbstractMapTileFragment.new()
var decoration: AbstractMapTileFragment = AbstractMapTileFragment.new()
var terrain: AbstractMapTileFragment = AbstractMapTileFragment.new()
var building: AbstractMapTileFragment = AbstractMapTileFragment.new()
var unit: AbstractMapTileFragment = AbstractMapTileFragment.new()
var damage: AbstractMapTileFragment = AbstractMapTileFragment.new()

var fragments: Array[AbstractMapTileFragment] = []

var neighbours: Dictionary[String, AbstractMapTile] = {}

var is_state_modified: bool = false


func _init(x: int, y: int) -> void:
	position.x = x
	position.y = y

	fragments  = [
		ground,
		frame,
		decoration,
		terrain,
		building,
		unit,
		damage,
	]


func has_content() -> bool:
	for fragment: AbstractMapTileFragment in fragments:
		if fragment.is_present():
			return true
	return false


func get_dict() -> Dictionary[String, Dictionary]:
	return {
		"ground" : ground.get_dict(),
		"frame" : frame.get_dict(),
		"decoration" : decoration.get_dict(),
		"terrain" : terrain.get_dict(),
		"building" : building.get_dict(),
		"unit" : unit.get_dict(),
		"damage" : damage.get_dict(),
	}


func wipe() -> void:
	unit.clear()
	building.clear()
	terrain.clear()
	decoration.clear()
	frame.clear()
	ground.clear()
	damage.clear()


func is_selectable(side: String) -> bool:
	if unit.is_present():
		return unit.tile.side == side
	elif building.is_present():
		return building.tile.side == side

	return false


func add_neighbour(direction: String, tile: AbstractMapTile) -> void:
	neighbours[direction] = tile


func get_neighbour(direction: String) -> AbstractMapTile:
	if neighbours.has(direction):
		return neighbours[direction]

	return null


func is_neighbour(tile: AbstractMapTile) -> bool:
	for direction: String in neighbours.keys():
		if neighbours[direction] == tile:
			return true
	return false


func can_acommodate_unit(moving_unit: BaseUnit = null) -> bool:
	if not ground.is_present():
		return false
	if ground.tile.unit_can_fly and (moving_unit == null or not moving_unit.can_fly):
		return false
	if unit.is_present():
		return false
	if building.is_present():
		return false
	if terrain.is_present():
		return terrain.tile.unit_can_stand

	return true


func can_pass_through(moving_unit: BaseUnit) -> bool:
	if not ground.is_present():
		return false
	if ground.tile.unit_can_fly and not moving_unit.can_fly:
		return false
	if building.is_present() and not moving_unit.can_fly:
		return false
	if has_enemy_unit(moving_unit.side, moving_unit.team):
		return false
	if terrain.is_present() and not moving_unit.can_fly:
		return terrain.tile.unit_can_stand

	return true


func has_enemy_unit(side: String, team: int = -1) -> bool:
	if unit.is_present():
		if unit.tile.side != side:
			if team != -1:
				return unit.tile.team != team
			return true
	return false


func has_allied_unit(team: int) -> bool:
	if unit.is_present():
		if team != 0:
			return unit.tile.team == team
	return false


func has_friendly_unit(side: String) -> bool:
	if unit.is_present() && unit.tile.side == side:
		return true
	return false


func has_enemy_building(side: String, team: int = 0) -> bool:
	if building.is_present():
		if building.tile.side != side:
			if team != 0:
				return building.tile.team != team
			return true
	return false


func has_allied_building(team: int) -> bool:
	if building.is_present():
		if team != 0:
			return building.tile.team == team
	return false


func has_friendly_building(side: String) -> bool:
	if building.is_present() && building.tile.side == side:
		return true
	return false


func neighbours_enemy_unit(side: String, team: int = 0) -> bool:
	for direction: String in neighbours.keys():
		if neighbours[direction].has_enemy_unit(side, team):
			return true
	return false


func can_attack_neightbour_enemy_unit(attacking_unit: BaseUnit) -> bool:
	for direction: String in neighbours.keys():
		if neighbours[direction].has_enemy_unit(attacking_unit.side, attacking_unit.team):
			if attacking_unit.can_attack(neighbours[direction].unit.tile):
				return true
	return false


func neighbours_enemy_building(side: String, team: int = 0) -> bool:
	for direction: String in neighbours.keys():
		if neighbours[direction].has_enemy_building(side, team):
			return true
	return false


func get_direction_to_neighbour(tile: AbstractMapTile) -> String:
	for direction: String in neighbours.keys():
		if neighbours[direction] == tile:
			return direction
	return ""


func can_unit_interact(interacting_unit: BaseUnit) -> bool:
	if not interacting_unit.has_moves():
		return false

	if has_enemy_unit(interacting_unit.side, interacting_unit.team) && interacting_unit.can_attack(unit.tile) && interacting_unit.has_attacks():
		return true

	if has_enemy_building(interacting_unit.side, interacting_unit.team) && interacting_unit.can_capture:
		return true

	return false


func has_friendly_hq(side: String) -> bool:
	if building.is_present() && building.tile.side == side && building.tile.template_name in ["modern_hq", "steampunk_hq", "futuristic_hq", "feudal_hq"]:
		return true
	return false


func has_friendly_hero(side: String) -> bool:
	if has_friendly_unit(side) && unit.tile.unit_class == "hero":
		return true
	return false


func is_ground_damage_possible() -> bool:
	if not ground.is_present():
		return false
	if unit.is_present():
		return false
	if building.is_present():
		return false
	if terrain.is_present():
		return false
	if damage.is_present():
		return false

	return true


func is_object_damage_possible() -> bool:
	return terrain.is_present() and terrain.tile.is_damageable()


func is_damageable() -> bool:
	return is_ground_damage_possible() or is_object_damage_possible()


func apply_invisibility() -> void:
	for fragment: AbstractMapTileFragment in fragments:
		if fragment.is_present() and fragment.tile.is_invisible:
			fragment.tile.hide_mesh()


func _settings_changed(key: String, _new_value: Variant) -> void:
	var shadows: bool = settings.get_option("shadows")
	var dec_shadows: bool = settings.get_option("dec_shadows")

	if key == "shadows" or key == "dec_shadows":
		if shadows:
			if ground.is_present():
				ground.tile.enable_shadow()

			if terrain.is_present():
				terrain.tile.enable_shadow()

			if building.is_present():
				building.tile.enable_shadow()

			if unit.is_present():
				unit.tile.enable_shadow()

			if dec_shadows:
				if frame.is_present():
					frame.tile.enable_shadow()
				if decoration.is_present():
					decoration.tile.enable_shadow()
			else:
				if frame.is_present():
					_disable_shadow(frame.tile, shadows)
				if decoration.is_present():
					_disable_shadow(decoration.tile, shadows)
		else:
			if ground.is_present():
				_disable_shadow(ground.tile, shadows)
			if frame.is_present():
				_disable_shadow(frame.tile, shadows)
			if decoration.is_present():
				_disable_shadow(decoration.tile, shadows)
			if terrain.is_present():
				_disable_shadow(terrain.tile, shadows)
			if building.is_present():
				_disable_shadow(building.tile, shadows)
			if unit.is_present():
				_disable_shadow(unit.tile, shadows)
	if key == "show_health":
		if _new_value:
			if unit.is_present():
				unit.tile.show_health()
		else:
			if unit.is_present():
				unit.tile.hide_health()


func _disable_shadow(tile: GameMapTile, shadow_setting: bool) -> void:
	if tile.shadow_override and shadow_setting:
		return

	tile.disable_shadow()
