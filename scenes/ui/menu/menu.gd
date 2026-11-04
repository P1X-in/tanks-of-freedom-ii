class_name MainMenuOptions
extends Control

@onready var campaign_button: TextureButton = $"campaign_button"
@onready var skirmish_button: TextureButton = $"skirmish_button"
@onready var multiplayer_button: TextureButton = $"multiplayer_button"
@onready var load_button: TextureButton = $"load_button"
@onready var editor_button: TextureButton = $"editor_button"
@onready var settings_button: TextureButton = $"settings_button"
@onready var online_button: TextureButton = $"online_button"
@onready var quit_button: TextureButton = $"quit_button"
@onready var animations: AnimationPlayer = $"animations"
@onready var gamepad_adapter: GamepadAdapter = $"/root/GamepadAdapter"

@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var mouse_layer: MouseLayerClass = $"/root/MouseLayer"

var main_menu: MainMenu
var recent_button_used: TextureButton = null


func _ready() -> void:
	set_process_input(true)
	campaign_button.grab_focus()

	if OS.has_feature("demo"):
		online_button.set_disabled(true)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		quit_button.grab_focus()

	if OS.is_debug_build():
		if event.is_action_pressed("cheat_capture"):
			main_menu.ui.hide_menu()
			main_menu._start_intro()


func bind_menu(menu: MainMenu) -> void:
	main_menu = menu


func _on_skirmish_button_pressed() -> void:
	recent_button_used = skirmish_button
	audio.play("menu_click")
	main_menu.open_picker()


func _on_multiplayer_button_pressed() -> void:
	recent_button_used = multiplayer_button
	audio.play("menu_click")
	main_menu.open_multiplayer()


func _on_load_button_pressed() -> void:
	recent_button_used = load_button
	audio.play("menu_click")
	main_menu.open_saves()


func _on_editor_button_pressed() -> void:
	audio.play("menu_click")
	recent_button_used = editor_button
	audio.stop()
	gamepad_adapter.disable()
	switcher.map_editor()


func _on_settings_button_pressed() -> void:
	recent_button_used = settings_button
	audio.play("menu_click")
	main_menu.open_settings()


func _on_campaign_button_pressed() -> void:
	recent_button_used = campaign_button
	audio.play("menu_click")
	main_menu.open_campaign_selection()


func _on_online_button_pressed() -> void:
	recent_button_used = online_button
	audio.play("menu_click")
	main_menu.open_online()


func _on_quit_button_pressed() -> void:
	mouse_layer.destroy()
	get_tree().quit()


func show_panel() -> void:
	animations.play("show")
	set_process_input(true)
	await get_tree().create_timer(0.1).timeout

	if recent_button_used != null:
		recent_button_used.grab_focus()
	else:
		campaign_button.grab_focus()


func hide_panel() -> void:
	set_process_input(false)
	animations.play("hide")
