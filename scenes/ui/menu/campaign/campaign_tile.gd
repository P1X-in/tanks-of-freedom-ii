class_name CampaignSelectionTile
extends Control


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

@onready var button: TextureButton = $"button"
@onready var icon_anchor: Control = $"icon_anchor"
@onready var label: Label = $"label"
@onready var tick: Sprite2D = $"tick"

var main_menu: MainMenu
var attached_icon: Node2D = null
var campaign_name: String


func bind_menu(menu: MainMenu) -> void:
	main_menu = menu


func set_up(visible_name: String, icon: Node2D, _campaign_name: String) -> void:
	campaign_name = _campaign_name
	label.set_text(visible_name)
	_set_icon(icon)
	button.set_disabled(false)
	tick.hide()


func set_locked(icon: Node2D) -> void:
	label.set_text("TR_LOCKED")
	_set_icon(icon)
	button.set_disabled(true)
	tick.hide()


func set_complete() -> void:
	tick.show()


func focus_tile() -> void:
	button.grab_focus()


func _set_icon(icon: Node2D) -> void:
	if attached_icon != null:
		attached_icon.queue_free()
		attached_icon = null

	if icon != null:
		icon_anchor.add_child(icon)
		#icon.set_scale(Vector2(2, 2))
		attached_icon = icon


func _on_button_pressed() -> void:
	audio.play("menu_click")
	main_menu.open_campaign_mission_selection(campaign_name)
	main_menu.ui.campaign_selection.last_campaign_tile_clicked = self
