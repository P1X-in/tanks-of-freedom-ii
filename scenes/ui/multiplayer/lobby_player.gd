class_name MultiplayerPlayer
extends Control


signal player_joined(index: int)
signal player_left(index: int)
signal state_changed(index: int)
signal swap_happened(index: int)


const AP_STEP: int = 50
const AP_MAX: int = 150


@onready var player: Label = $"player"

@onready var icon_anchor: Control = $"icon"

@onready var join_button: TextureButton = $"join"
@onready var join_button_label: Label = $"join/label"
@onready var ap_button: TextureButton = $"starting_ap"
@onready var ap_button_label: Label = $"starting_ap/label"
@onready var ap_button_label2: Label = $"starting_ap_label"
@onready var team_button: TextureButton = $"team"
@onready var team_button_label: Label = $"team/label"
@onready var team_button_label2: Label = $"team_label"
@onready var swap_button: TextureButton = $"swap"

var type: String = "human"
var side: String
var ap: int

var player_peer_id: int

@export var team: int = 1
var original_team: int
@export var index: int = 0
@export var swap_target: NodePath
var swap_target_node: MultiplayerPlayer
var attached_icon: Node2D
var locked_out: bool = false
var ai_mode: bool = false

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"
var icons: IconsFactory = IconsFactory.new()


func _ready() -> void:
	swap_target_node = get_node(swap_target)
	original_team = team


func fill_panel(player_side: String) -> void:
	_reset_labels()

	side = player_side
	_set_icon(icons.get_named_icon(side + "_gem"))

	if not multiplayer.is_server():
		ap_button.hide()
		ap_button_label2.show()
		team_button.hide()
		team_button_label2.show()
		swap_button.hide()


func _reset_labels() -> void:
	if attached_icon != null:
		attached_icon.queue_free()
		attached_icon = null

	ap = AP_STEP
	side = ""
	team = original_team
	type = "human"
	player_peer_id = -1
	locked_out = false
	ai_mode = false

	_update_join_label()
	_update_ap_label()
	_update_team_label()

	ap_button.show()
	ap_button_label2.hide()
	team_button.show()
	team_button_label2.hide()
	swap_button.show()

	if index == 0:
		swap_button.hide()


func _set_icon(new_icon: Node2D) -> void:
	if attached_icon != null:
		attached_icon.queue_free()
		attached_icon = null

	if new_icon != null:
		icon_anchor.add_child(new_icon)
		attached_icon = new_icon


func _update_join_label() -> void:
	join_button.show()
	if player_peer_id == null:
		if ai_mode:
			if type == "human":
				join_button_label.set_text(tr("TR_HUMAN"))
			else:
				join_button_label.set_text(tr("TR_AI"))
		else:
			join_button_label.set_text(tr("TR_JOIN"))
	else:
		join_button_label.set_text(tr("TR_LEAVE"))
		if player_peer_id != multiplayer.get_unique_id():
			join_button.hide()
	if locked_out or (type == "ai" and not multiplayer.is_server()):
		join_button.hide()

	if player_peer_id == null:
		if type == "human":
			player.set_text(tr("TR_UNASSIGNED"))
		else:
			player.set_text(tr("TR_AI"))
	else:
		if multiplayer_srv.players.has(player_peer_id):
			player.set_text(multiplayer_srv.players[player_peer_id]["name"])


func lock_side() -> void:
	locked_out = true
	_update_join_label()


func unlock_side() -> void:
	locked_out = false
	ai_mode = false
	_update_join_label()


func switch_to_ai() -> void:
	ai_mode = true
	_update_join_label()


func _update_ap_label() -> void:
	ap_button_label.set_text(str(ap) + " AP")
	ap_button_label2.set_text(str(ap) + " AP")


func _update_team_label() -> void:
	team_button_label.set_text(tr("TR_TEAM") + " " + str(team))
	team_button_label2.set_text(tr("TR_TEAM") + " " + str(team))


func _on_starting_ap_pressed() -> void:
	audio.play("menu_click")
	ap += AP_STEP
	if ap > AP_MAX:
		ap = 0
	_update_ap_label()
	state_changed.emit(index)


func _on_swap_pressed() -> void:
	audio.play("menu_click")
	_perform_panel_swap()
	swap_happened.emit(index)


func _perform_panel_swap() -> void:
	var own_type: String = type
	var own_side: String = side
	var own_ap: int = ap
	var own_team: int = team
	var own_peer_id: int = player_peer_id
	var own_lock: bool = locked_out
	var own_ai: bool = ai_mode

	fill_panel(swap_target_node.side)
	type = swap_target_node.type
	ap = swap_target_node.ap
	team = swap_target_node.team
	player_peer_id = swap_target_node.player_peer_id
	locked_out = swap_target_node.locked_out
	ai_mode = swap_target_node.ai_mode
	_update_join_label()
	_update_ap_label()
	_update_team_label()

	swap_target_node.fill_panel(own_side)
	swap_target_node.type = own_type
	swap_target_node.ap = own_ap
	swap_target_node.team = own_team
	swap_target_node.player_peer_id = own_peer_id
	swap_target_node.locked_out = own_lock
	swap_target_node.ai_mode = own_ai
	swap_target_node._update_join_label()
	swap_target_node._update_ap_label()
	swap_target_node._update_team_label()


func _on_team_pressed() -> void:
	team += 1
	if team > 4:
		team = 1
	_update_team_label()
	state_changed.emit(index)



func _on_join_pressed() -> void:
	if player_peer_id == -1:
		if ai_mode:
			if type == "human":
				_set_type("ai")
			else:
				_set_type("human")
			state_changed.emit(index)
		else:
			_set_peer_id(multiplayer.get_unique_id())
			player_joined.emit(index)
	else:
		_set_peer_id(-1)
		player_left.emit(index)


func _set_peer_id(peer_id: int) -> void:
	type = "human"
	player_peer_id = peer_id
	_update_join_label()


func _set_ap(new_ap: int) -> void:
	ap = new_ap
	_update_ap_label()


func _set_team(new_team: int) -> void:
	team = new_team
	_update_team_label()


func _set_type(new_type: String) -> void:
	type = new_type
	_update_join_label()
