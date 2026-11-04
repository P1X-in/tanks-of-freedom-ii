class_name SummaryView
extends Node2D


var board: GameBoard
@onready var menu_button: TextureButton = $"menu_button"
@onready var restart_button: TextureButton = $"restart_button"
@onready var next_mission_button: TextureButton = $"next_mission_button"
@onready var next_mission_button_label: Label = $"next_mission_button/label"

@onready var mission_complete: Label = $"background/mission_complete"
@onready var mission_failed: Label = $"background/mission_failed"

@onready var blue_wins: Label = $"background/blue_wins"
@onready var red_wins: Label = $"background/red_wins"
@onready var green_wins: Label = $"background/green_wins"
@onready var yellow_wins: Label = $"background/yellow_wins"
@onready var black_wins: Label = $"background/black_wins"
@onready var game_draw: Label = $"background/game_draw"

@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var gamepad_adapter: GamepadAdapter = $"/root/GamepadAdapter"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"
@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"

@onready var points_panels: Dictionary[String, SidePointsSummary] = {
	"blue": $"points/HBoxContainer/SummaryViewPoints0",
	"red": $"points/HBoxContainer/SummaryViewPoints1",
	"yellow": $"points/HBoxContainer/SummaryViewPoints2",
	"green": $"points/HBoxContainer/SummaryViewPoints3",
	"black": $"points/HBoxContainer/SummaryViewPoints4",
}


func configure_winner(winner: String) -> void:
	gamepad_adapter.enable()
	restart_button.show()
	_clear_points()

	if match_setup.campaign_win:
		if match_setup.has_won:
			mission_complete.show()
			_setup_next_mission()
			next_mission_button.grab_focus()
			audio.play("fanfare")
		else:
			mission_failed.show()
			restart_button.grab_focus()
			audio.play("failfare")
	else:
		match winner:
			"blue":
				blue_wins.show()
			"red":
				red_wins.show()
			"yellow":
				yellow_wins.show()
			"green":
				green_wins.show()
			"black":
				black_wins.show()
			"none":
				game_draw.show()
				_show_points()

		menu_button.grab_focus()
		audio.play("fanfare")


func disable_restart() -> void:
	restart_button.hide()
	menu_button.grab_focus()


func _setup_next_mission() -> void:
	next_mission_button.show()
	if campaign.is_campaign_complete(match_setup.campaign_name):
		next_mission_button_label.set_text("TR_FINISH")


func _on_menu_button_pressed() -> void:
	gamepad_adapter.disable()
	match_setup.reset()
	multiplayer_srv.close_game()
	switcher.main_menu()
	audio.play("menu_click")



func _on_restart_button_pressed() -> void:
	gamepad_adapter.disable()
	if match_setup.restore_save_id != "":
		match_setup.restore_save_id = ""
		match_setup.restore_setup()
	match_setup.has_won = false
	switcher.board()
	audio.play("menu_click")


func _on_next_mission_button_pressed() -> void:
	if campaign.is_campaign_complete(match_setup.campaign_name):
		match_setup.animate_medal = true
	gamepad_adapter.disable()
	switcher.main_menu()
	audio.play("menu_click")


func _clear_points() -> void:
	for panel: Node in points_panels.values():
		panel.hide()


func _show_points() -> void:
	for player_data: Dictionary in board.state.players:
		_show_points_for_player(player_data)


func _show_points_for_player(player_data: Dictionary[String, Variant]) -> void:
	if points_panels.has(player_data["side"]):
		points_panels[player_data["side"]].show()
		points_panels[player_data["side"]].show_player_points(player_data, board)
