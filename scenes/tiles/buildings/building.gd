class_name BaseBuilding
extends GameMapTile


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

@onready var animations: AnimationPlayer = $"animations"

@export var side: String = "neutral"
var team: int = 0

@export var require_crew: bool = true

@export var ap_gain: int = 5

@export var capture_value: int = 70

@export var uses_metallic_material: bool = false

var abilities: Array[ProductionAbility] = []


func get_dict() -> Dictionary[String, Variant]:
	var new_dict: Dictionary[String, Variant] = super.get_dict()
	new_dict["side"] = side
	new_dict["abilities"] = _get_abilities_status()

	return new_dict


func set_side(new_side: String) -> void:
	side = new_side


func set_team(new_team: int) -> void:
	team = new_team


func set_side_materials(_base_material: Material, _desaturated_material: Material) -> void:
	set_side_material(_base_material)


func set_side_material(material: Material) -> void:
	$"mesh".set_surface_override_material(0, material)


func register_ability(ability: ProductionAbility) -> void:
	abilities.append(ability)


func animate_coin() -> void:
	animations.play("ap_gain")


func sfx_effect(sfx_name: String) -> void:
	if not audio.sounds_enabled:
		return

	var audio_player: AudioStreamPlayer3D = get_node_or_null("audio/" + sfx_name)
	if audio_player != null:
		audio_player.play()


func _get_abilities_status() -> Dictionary[String, bool]:
	var status: Dictionary[String, bool] = {}

	for ability: ProductionAbility in abilities:
		status["ability" + str(ability.index)] = ability.disabled

	return status


func restore_abilities_status(status: Dictionary[String, bool]) -> void:
	var key: String
	for ability: ProductionAbility in abilities:
		key = "ability" + str(ability.index)
		if status.has(key):
			ability.disabled = status[key]


func disable_dlc_abilities(editor_version: int) -> void:
	for ability: ProductionAbility in abilities:
		if ability.dlc_version > editor_version:
			ability.disabled = true
