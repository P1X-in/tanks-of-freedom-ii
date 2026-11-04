class_name EndTurnConfirm
extends Node2D


@onready var no_button: TextureButton = $"no_button"
@onready var yes_button: TextureButton = $"yes_button"

@onready var gamepad_adapter: GamepadAdapterClass = $"/root/GamepadAdapter"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"


var board: GameBoard = null


func show_panel() -> void:
	show()
	gamepad_adapter.enable()
	no_button.grab_focus()


func _on_no_button_pressed() -> void:
	audio.play("menu_back")
	gamepad_adapter.disable()
	board.close_end_turn_confirm_panel()


func _on_yes_button_pressed() -> void:
	audio.play("menu_click")
	gamepad_adapter.disable()
	board.close_end_turn_confirm_panel()
	board.end_turn()
