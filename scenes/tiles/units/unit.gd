class_name BaseUnit
extends GameMapTile


signal move_finished


const MAX_LEVEL: int = 3
const EXP_PER_LEVEL: int = 2


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

@onready var animations: AnimationPlayer = $"animations"
@onready var spotlight: SpotLight3D = $"mesh_anchor/activity_light"
@onready var explosion: ExplosionFx = $"explosion"
@onready var level_star: Node3D = $"voxel_star"

var enable_healthbar: bool = false
@onready var healthbar_sprite: Sprite3D = $"mesh_anchor/healthbar"
@onready var healthbar: TextureProgressBar = $"mesh_anchor/healthbar/SubViewport/bar"
@onready var healthbar_lv1: Node2D = $"mesh_anchor/healthbar/SubViewport/level1"
@onready var healthbar_lv2: Node2D = $"mesh_anchor/healthbar/SubViewport/level2"
@onready var healthbar_lv3: Node2D = $"mesh_anchor/healthbar/SubViewport/level3"

@onready var energybar: TextureProgressBar = $"mesh_anchor/healthbar/SubViewport/energy"

@export var unit_name: String = ""
@export var side: String = "neutral"
var team: int = -1
@export var material_type: String = "normal"

@export var max_hp: int = 10
var hp: int = 0
@export var max_move: int = 4
var move: int = 0
@export var attack: int = 7
@export var armor: int = 2
@export var can_capture: bool = false
@export var can_fly: bool = false
@export var max_attacks: int = 1
@export var uses_metallic_material: bool = false
@export var unit_value: int = 0
@export var unit_class: String = ""
var attacks: int = 1
var level: int = 0
var experience: int = 0
var kills: int = 0

# AI modifiers
var ai_paused: bool = false
var tether_point: Vector2 = Vector2(0, 0)
var tether_length: int = 0
@export var perform_extra_lookup: bool = false
# AI modifiers end

var modifiers: Dictionary[String, int] = {}
var passive_ability: PassiveHeroAbility = null
var active_abilities: Array[UnitAbility] = []
var allow_level_up: bool = true

var unit_rotations: Dictionary[String, int] = {
	"s" : 0,
	"n" : 180,
	"e" : 90,
	"w" : 270,
}
var unit_translations: Dictionary[String, Vector3] = {
	"n" : Vector3(0, 0, -8),
	"s" : Vector3(0, 0, 8),
	"e" : Vector3(8, 0, 0),
	"w" : Vector3(-8, 0, 0),
}
var current_path: Array[String] = []
var current_path_index: int = 0


var base_material: Material
var desaturated_material: Material


func _ready() -> void:
	animations.animation_finished.connect(_on_animation_finished)
	$"mesh_anchor/healthbar".texture = $"mesh_anchor/healthbar/SubViewport".get_texture()


func reset() -> void:
	var stats: Dictionary[String, int] = get_stats_with_modifiers()

	hp = stats["max_hp"]
	move = stats["max_move"]
	attacks = stats["max_attacks"]
	_update_healthbar()
	_update_energy()
	_update_level()


func get_dict() -> Dictionary[String, Variant]:
	var new_dict: Dictionary[String, Variant] = super.get_dict()
	new_dict["side"] = side
	new_dict["modifiers"] = modifiers
	new_dict["ai_paused"] = ai_paused
	new_dict["stats"] = get_stats_with_modifiers()
	new_dict["abilities"] = _get_abilities_status()
	new_dict["team"] = team

	return new_dict


func set_side(new_side: String) -> void:
	side = new_side


func set_side_materials(_base_material: Material, _desaturated_material: Material) -> void:
	base_material = _base_material
	desaturated_material = _desaturated_material
	set_side_material(base_material)


func set_side_material(material: Material) -> void:
	if material == null:
		return

	$"mesh_anchor/mesh".set_surface_override_material(0, material)

	var additional_mesh: MeshInstance3D

	additional_mesh = get_node_or_null("mesh_anchor/mesh2")
	if additional_mesh != null:
		additional_mesh.set_surface_override_material(0, material)

	additional_mesh = get_node_or_null("mesh_anchor/mesh3")
	if additional_mesh != null:
		additional_mesh.set_surface_override_material(0, material)


func get_stats() -> Dictionary[String, int]:
	var stats: Dictionary[String, int] = {
		"hp" : hp,
		"move" : move,
		"attack" : attack,
		"armor" : armor,
		"max_move" : max_move,
		"max_hp" : max_hp,
		"attacks" : attacks,
		"max_attacks" : max_attacks,
		"level" : level,
		"experience" : experience,
		"kills" : kills,
	}

	return stats


func get_stats_with_modifiers() -> Dictionary[String, int]:
	var stats: Dictionary[String, int] = get_stats()

	for stat_key: String in stats:
		if modifiers.has(stat_key):
			stats[stat_key] += modifiers[stat_key]

	return _apply_experience_modifiers(stats)


func _apply_experience_modifiers(stats: Dictionary[String, int]) -> Dictionary[String, int]:
	if level > 1:
		stats["armor"] += 1
	if level > 2:
		stats["max_move"] += 1

	return stats


func get_move() -> int:
	var stats: Dictionary[String, int] = get_stats_with_modifiers()
	return stats["move"]


func has_moves() -> bool:
	return move > 0


func use_move(value: int) -> void:
	move -= value
	if move < 1:
		remove_highlight()
	_update_energy()


func use_all_moves() -> void:
	use_move(move)


func restore_move(value: int) -> void:
	move += value
	restore_highlight()
	_update_energy()


func reset_move() -> void:
	var stats: Dictionary[String, int] = get_stats_with_modifiers()
	move = stats["max_move"]
	restore_highlight()
	_update_energy()


func replenish_moves() -> void:
	reset_move()
	var stats: Dictionary[String, int] = get_stats_with_modifiers()
	attacks = stats["max_attacks"]


func remove_moves() -> void:
	attacks = 0
	use_all_moves()


func can_attack(_unit: BaseUnit) -> bool:
	return true


func can_kill(unit: BaseUnit) -> bool:
	if not has_attacks() or not has_moves() or not can_attack(unit):
		return false

	return has_enough_power_to_kill(unit)


func can_retaliate(unit: BaseUnit) -> bool:
	if not has_moves() or not can_attack(unit):
		return false

	return true


func has_enough_power_to_kill(unit: BaseUnit) -> bool:
	return get_attack() >= unit.hp + unit.get_armor()


func has_attacks() -> bool:
	return attacks > 0


func use_attack() -> void:
	attacks -= 1


func rotate_unit_to_direction(direction: String) -> void:
	if not unit_rotations.has(direction):
		return

	var unit_rotation: int = unit_rotations[direction]
	set_rotation(Vector3(0, deg_to_rad(unit_rotation), 0))
	current_rotation = unit_rotation


func animate_path(path: Array[String]) -> void:
	current_path = path
	current_path_index = 0
	_animate_initial_path_segment()


func _animate_initial_path_segment() -> void:
	var direction: String = current_path[current_path_index]
	move_in_direction(direction)


func _animate_next_path_segment() -> void:
	if current_path.size() == 0:
		return

	var direction: String = current_path[current_path_index]
	_reset_anchor_position()
	set_position(get_position() + unit_translations[direction])
	current_path_index += 1
	direction = current_path[current_path_index]
	move_in_direction(direction)


func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "move":
		_animate_next_path_segment()


func move_in_direction(direction: String) -> void:
	rotate_unit_to_direction(direction)
	if current_path_index < current_path.size() - 1:
		animations.play("move")
		sfx_effect("move")
	else:
		move_finished.emit()


func stop_animations() -> void:
	current_path = []
	current_path_index = 0
	animations.stop()
	_reset_anchor_position()
	level_star.hide()
	move_finished.emit()


func _reset_anchor_position() -> void:
	$"mesh_anchor".set_position(Vector3(0, 0, 0))


func reset_position_for_tile_view() -> void:
	var mesh_position: Vector3 = $"mesh_anchor/mesh".get_position()
	mesh_position.y = 0

	$"mesh_anchor/mesh".set_position(mesh_position)
	remove_highlight()


func show_explosion() -> void:
	explosion.explode_a_bit()


func receive_damage(value: int) -> void:
	if ai_paused:
		return

	var final_damage: int = value - get_armor()
	if final_damage < 0:
		final_damage = 0

	receive_direct_damage(final_damage)


func receive_direct_damage(value: int) -> void:
	if ai_paused:
		return

	hp -= value
	if hp < 0:
		hp = 0
	_update_healthbar()


func set_hp(value: int) -> void:
	hp = value
	_update_healthbar()


func is_alive() -> bool:
	return hp > 0


func is_damaged() -> bool:
	return hp < max_hp


func get_attack() -> int:
	var stats: Dictionary[String, int] = get_stats_with_modifiers()
	return stats["attack"]


func get_armor() -> int:
	var stats: Dictionary[String, int] = get_stats_with_modifiers()
	return stats["armor"]


func remove_highlight() -> void:
	set_side_material(desaturated_material)
	#$"mesh_anchor/activity_light".hide()


func restore_highlight() -> void:
	if ai_paused:
		return
	set_side_material(base_material)
	#spotlight.show()


func sfx_effect(sfx_name: String) -> void:
	if not audio.sounds_enabled:
		return

	var audio_player: AudioStreamPlayer = get_node_or_null("audio/" + sfx_name)
	if audio_player != null:
		audio_player.play()


func give_sfx_effect(sfx_name: String) -> AudioStreamPlayer:
	if not audio.sounds_enabled:
		return null

	var audio_player: AudioStreamPlayer = get_node_or_null("audio/" + sfx_name)
	if audio_player != null:
		$"audio".remove_child(audio_player)
		return audio_player
	return null


func register_ability(ability: UnitAbility) -> void:
	if ability.TYPE == "active":
		active_abilities.append(ability)


func has_active_ability() -> bool:
	return active_abilities.size() > 0 and level > 0


func ability_cd_tick_down() -> void:
	for ability: UnitAbility in active_abilities:
		ability.cd_tick_down()


func reset_cooldown() -> void:
	for ability: UnitAbility in active_abilities:
		ability.reset_cooldown()


func activate_all_cooldowns(board: GameBoard) -> void:
	for ability: UnitAbility in active_abilities:
		ability.activate_cooldown(board)


func apply_modifier(modifier_name: String, value: int) -> void:
	modifiers[modifier_name] = value


func clear_modifiers() -> void:
	modifiers.clear()


func score_kill() -> void:
	kills += 1
	gain_exp()


func gain_exp() -> void:
	if not is_max_level():
		experience += 1

		if experience == EXP_PER_LEVEL:
			experience = 0
			level_up()


func level_up() -> void:
	if not is_max_level() and allow_level_up:
		level += 1
		animations.play("level_up")
		sfx_effect("level_up")
		_update_level()


func is_max_level() -> bool:
	return level >= MAX_LEVEL


func heal(value: int) -> void:
	var stats: Dictionary[String, int] = get_stats_with_modifiers()
	hp += value
	if hp > stats["max_hp"]:
		hp = stats["max_hp"]
	_update_healthbar()


func get_value() -> int:
	return unit_value + level * 10


func disable_shadow() -> void:
	super.disable_shadow()

	$"mesh_anchor/mesh".cast_shadow = 0

	var additional_mesh: MeshInstance3D

	additional_mesh = get_node_or_null("mesh_anchor/mesh2")
	if additional_mesh != null:
		additional_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	additional_mesh = get_node_or_null("mesh_anchor/mesh3")
	if additional_mesh != null:
		additional_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _get_abilities_status() -> Dictionary[String, Array]:
	var status: Dictionary[String, Array] = {}

	for ability: UnitAbility in active_abilities:
		status["ability" + str(ability.index)] = [ability.disabled, ability.cd_turns_left]

	return status


func restore_from_state(state: Dictionary[String, Variant]) -> void:
	if state.has("tags"):
		scripting_tags = state["tags"]
	hp = state["stats"]["hp"]
	move = state["stats"]["move"]
	attacks = state["stats"]["attacks"]
	level = int(state["stats"]["level"])
	experience = int(state["stats"]["experience"])
	kills = int(state["stats"]["kills"])
	team = state["team"]
	modifiers = Dict.map_int(state["modifiers"])

	_update_healthbar()
	_update_energy()
	_update_level()

	if move < 1:
		remove_highlight()

	for ability: UnitAbility in active_abilities:
		if state["abilities"].has("ability" + str(ability.index)):
			ability.disabled = state["abilities"]["ability" + str(ability.index)][0]
			ability.cd_turns_left = state["abilities"]["ability" + str(ability.index)][1]


func disable_dlc_abilities(editor_version: int) -> void:
	for ability: UnitAbility in active_abilities:
		if ability.dlc_version > editor_version:
			ability.disabled = true


func is_hero() -> bool:
	return false


func _update_healthbar() -> void:
	if healthbar != null:
		healthbar.value = hp


func _update_level() -> void:
	if healthbar == null:
		return
	healthbar_lv1.hide()
	healthbar_lv2.hide()
	healthbar_lv3.hide()
	if level == 1:
		healthbar_lv1.show()
	if level == 2:
		healthbar_lv2.show()
	if level == 3:
		healthbar_lv3.show()


func _update_energy() -> void:
	if energybar != null:
		energybar.value = move
		energybar.max_value = max_move


func enable_health() -> void:
	enable_healthbar = true
	show_health()


func show_health() -> void:
	if not enable_healthbar:
		return
	healthbar_sprite.show()


func hide_health() -> void:
	healthbar_sprite.hide()
