class_name StoryDialogView
extends Node2D

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

@onready var text: Label = $"background/text"
@onready var continue_button: TextureButton = $"background/continue"

@onready var left_actor: Node2D = $"background/actor_left"
@onready var left_actor_portrait: TileView = $"background/actor_left/actor_view"
@onready var left_actor_name: Label = $"background/actor_left/name"

@onready var right_actor: Node2D = $"background/actor_right"
@onready var right_actor_portrait: TileView = $"background/actor_right/actor_view"
@onready var right_actor_name: Label = $"background/actor_right/name"


func show_panel() -> void:
	show()
	call_deferred("_continue_grab_focus")

func set_actor(actor_details: Dictionary[String, Variant]) -> void:
	left_actor.hide()
	left_actor_portrait.clear()
	right_actor.hide()
	right_actor_portrait.clear()

	if actor_details['side'] == 'left':
		left_actor.show()
		left_actor_name.set_text(actor_details['name'])
		left_actor_portrait.set_tile(actor_details['portrait_tile'], 90)
	elif actor_details['side'] == 'right':
		right_actor.show()
		right_actor_name.set_text(actor_details['name'])
		right_actor_portrait.set_tile(actor_details['portrait_tile'], 0)


func set_text(dialog_text: String) -> void:
	text.set_text(dialog_text)


func set_font_size(font_size: int) -> void:
	text.label_settings.font_size = font_size


func _continue_grab_focus() -> void:
	continue_button.grab_focus()


func _on_continue_pressed() -> void:
	audio.play("menu_click")
	hide()
