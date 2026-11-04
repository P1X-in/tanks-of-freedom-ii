class_name ChangelogView
extends Control


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

@onready var animations: AnimationPlayer = $"animations"
@onready var back_button: TextureButton = $"widgets/back_button"

var main_menu: MainMenu


func bind_menu(menu: MainMenu) -> void:
	main_menu = menu


func _ready() -> void:
	set_process_input(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		_on_back_button_pressed()


func _on_back_button_pressed() -> void:
	audio.play("menu_back")
	main_menu.close_changelog()


func show_panel() -> void:
	animations.play("show")
	set_process_input(true)
	await get_tree().create_timer(0.1).timeout
	back_button.grab_focus()


func hide_panel() -> void:
	animations.play("hide")
	set_process_input(false)
