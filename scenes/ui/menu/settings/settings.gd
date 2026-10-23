class_name SettingsView
extends Control


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var settings: GameSettings = $"/root/Settings"

@onready var animations: AnimationPlayer = $"animations"

@onready var general_button: TextureButton = $"widgets/tabs/general"
@onready var video_button: TextureButton = $"widgets/tabs/video"
@onready var audio_button: TextureButton = $"widgets/tabs/audio"
@onready var gameplay_button: TextureButton = $"widgets/tabs/gameplay"
@onready var controls_button: TextureButton = $"widgets/tabs/controls"
@onready var back_button: TextureButton = $"widgets/back_button"

@onready var general_panel: SettingsCategoryPanel = $"widgets/boxes/settings_general"
@onready var video_panel: SettingsCategoryPanel = $"widgets/boxes/settings_video"
@onready var audio_panel: SettingsCategoryPanel = $"widgets/boxes/settings_audio"
@onready var gameplay_panel: SettingsCategoryPanel = $"widgets/boxes/settings_gameplay"
@onready var multiplayer_panel: SettingsCategoryPanel = $"widgets/boxes/settings_multi"

@onready var help: Control = $"help"
@onready var help_text: Label = $"help/text"


var main_menu: MainMenu
var game_board: GameBoard


func bind_menu(menu: MainMenu) -> void:
	main_menu = menu


func bind_board_menu(board: GameBoard) -> void:
	game_board = board


func _ready() -> void:
	set_process_input(false)
	for category_panel: SettingsCategoryPanel in $widgets/boxes.get_children():
		category_panel.help_requested.connect(show_help)
		category_panel.clear_help_requested.connect(hide_help)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		_on_back_button_pressed()


func _on_back_button_pressed() -> void:
	hide_help()
	audio.play("menu_back")
	if main_menu:
		main_menu.close_settings()
	if game_board:
		game_board.close_settings()


func show_panel() -> void:
	hide_help()
	general_panel.show()
	video_panel.hide()
	audio_panel.hide()
	gameplay_panel.hide()
	multiplayer_panel.hide()
	controls_button.show()
	animations.play("show")
	set_process_input(true)
	await get_tree().create_timer(0.1).timeout
	general_button.grab_focus()


func hide_panel() -> void:
	hide_help()
	animations.play("hide")
	set_process_input(false)


func hide_controls_button() -> void:
	controls_button.hide()


func _on_general_pressed() -> void:
	general_panel.show()
	video_panel.hide()
	audio_panel.hide()
	gameplay_panel.hide()
	multiplayer_panel.hide()
	audio.play("menu_click")


func _on_video_pressed() -> void:
	general_panel.hide()
	video_panel.show()
	audio_panel.hide()
	gameplay_panel.hide()
	multiplayer_panel.hide()
	audio.play("menu_click")


func _on_audio_pressed() -> void:
	video_panel.hide()
	general_panel.hide()
	audio_panel.show()
	gameplay_panel.hide()
	multiplayer_panel.hide()
	audio.play("menu_click")


func _on_gameplay_pressed() -> void:
	video_panel.hide()
	general_panel.hide()
	audio_panel.hide()
	gameplay_panel.show()
	multiplayer_panel.hide()
	audio.play("menu_click")


func _on_multiplayer_pressed() -> void:
	video_panel.hide()
	general_panel.hide()
	audio_panel.hide()
	gameplay_panel.hide()
	multiplayer_panel.show()
	audio.play("menu_click")


func show_help(text: String) -> void:
	help_text.set_text(text)
	help.show()


func hide_help() -> void:
	help.hide()


func _on_controls_pressed() -> void:
	audio.play("menu_click")
	if main_menu:
		main_menu.open_controls()
