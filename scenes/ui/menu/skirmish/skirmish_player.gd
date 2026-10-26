class_name SkirmishPlayer
extends Control


const PLAYER_HUMAN: String = "human"
const PLAYER_AI: String = "ai"
const PLAYER_HUMAN_LABEL: String = "TR_HUMAN"
const PLAYER_AI_LABEL: String = "AI"

const AP_STEP: int = 50
const AP_MAX: int = 150

@onready var blue_player: Label = $"blue_player"
@onready var red_player: Label = $"red_player"
@onready var yellow_player: Label = $"yellow_player"
@onready var green_player: Label = $"green_player"
@onready var black_player: Label = $"black_player"

@onready var blue_border: Sprite2D = $"border_blue"
@onready var red_border: Sprite2D = $"border_red"
@onready var yellow_border: Sprite2D = $"border_yellow"
@onready var green_border: Sprite2D = $"border_green"
@onready var black_border: Sprite2D = $"border_black"

@onready var type_button: Label = $"player_type/label"
@onready var ap_button: Label = $"starting_ap/label"
@onready var team_button: Label = $"team/label"
@onready var swap_button: TextureButton = $"swap"

var side: String
var ap: int
var type: String
@export var team: int = 1
@export var index: int = 0
@export var swap_target: NodePath
var swap_target_node: SkirmishPlayer

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"


func _ready() -> void:
	swap_target_node = get_node(swap_target)


func fill_panel(player_side: String) -> void:
	_reset_labels()

	side = player_side

	match player_side:
		"blue":
			blue_player.show()
			blue_border.show()
		"red":
			red_player.show()
			red_border.show()
		"yellow":
			yellow_player.show()
			yellow_border.show()
		"green":
			green_player.show()
			green_border.show()
		"black":
			black_player.show()
			black_border.show()


func _reset_labels() -> void:
	blue_player.hide()
	red_player.hide()
	yellow_player.hide()
	green_player.hide()
	black_player.hide()

	blue_border.hide()
	red_border.hide()
	yellow_border.hide()
	green_border.hide()
	black_border.hide()

	ap = AP_STEP
	type = PLAYER_HUMAN
	side = ""

	_update_type_label()
	_update_ap_label()
	_update_team_label()

	if index == 0:
		swap_button.hide()


func _update_type_label() -> void:
	if type == PLAYER_HUMAN:
		type_button.set_text(PLAYER_HUMAN_LABEL)
	else:
		type_button.set_text(PLAYER_AI_LABEL)


func _update_ap_label() -> void:
	ap_button.set_text(str(ap) + " AP")


func _update_team_label() -> void:
	team_button.set_text(tr("TR_TEAM") + " " + str(team))


func _on_player_type_pressed() -> void:
	audio.play("menu_click")
	if type == PLAYER_HUMAN:
		type = PLAYER_AI
	else:
		type = PLAYER_HUMAN
	_update_type_label()


func _on_starting_ap_pressed() -> void:
	audio.play("menu_click")
	ap += AP_STEP
	if ap > AP_MAX:
		ap = 0
	_update_ap_label()


func _on_swap_pressed() -> void:
	audio.play("menu_click")
	var own_side: String = side
	var own_ap: int = ap
	var own_type: String = type
	var own_team: int = team

	fill_panel(swap_target_node.side)
	ap = swap_target_node.ap
	type = swap_target_node.type
	team = swap_target_node.team
	_update_type_label()
	_update_ap_label()
	_update_team_label()

	swap_target_node.fill_panel(own_side)
	swap_target_node.ap = own_ap
	swap_target_node.type = own_type
	swap_target_node.team = own_team
	swap_target_node._update_type_label()
	swap_target_node._update_ap_label()
	swap_target_node._update_team_label()

func _on_team_pressed() -> void:
	team += 1
	if team > 4:
		team = 1
	_update_team_label()
