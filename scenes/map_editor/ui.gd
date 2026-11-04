class_name MapEditorUI
extends Control

@onready var settings: GameSettings = $"/root/Settings"

@onready var radial: RadialView = $"radial/radial"
@onready var picker: MapPicker = $"picker/picker"
@onready var controls: Control = $"controls/editor"
@onready var story: StoryEditor = $"story/StoryEditor"
@onready var minimap: Minimap = $"minimap"
@onready var minimap_animations: AnimationPlayer = $"minimap/animations"

@onready var position_label: Label = $"position/label"
@onready var map_name_wrapper: MarginContainer = $"map_name"
@onready var map_name_label: Label = $"map_name/inner/label"

@onready var tile_animations: AnimationPlayer = $"tile/animations"
@onready var tile_prev: TileView = $"tile/wrapper/tile_view_prev"
@onready var tile_current: TileView = $"tile/wrapper/tile_view_current"
@onready var tile_next: TileView = $"tile/wrapper/tile_view_next"
@onready var type_prev: TileView = $"tile/wrapper/tile_type_prev"
@onready var type_next: TileView = $"tile/wrapper/tile_type_next"

# Edge pan
@onready var edge_pan_left: Control = $"edge_pan/left"
@onready var edge_pan_right: Control = $"edge_pan/right"
@onready var edge_pan_top: Control = $"edge_pan/top"
@onready var edge_pan_bottom: Control = $"edge_pan/bottom"


var icons: IconsFactory = preload("res://scenes/ui/icons/icons.gd").new()


func _ready() -> void:
	map_name_label.set_message_translation(false)
	map_name_label.notification(NOTIFICATION_TRANSLATION_CHANGED)
	show_controls()


func update_position(x: int, y: int) -> void:
	position_label.set_text("[" + str(x) + ", " + str(y) + "]")


func set_tile_prev(tile: GameMapTile, t_rotation: int) -> void:
	tile_prev.set_tile(tile, t_rotation)


func set_tile_current(tile: GameMapTile, t_rotation: int) -> void:
	tile_current.set_tile(tile, t_rotation)


func set_tile_next(tile: GameMapTile, t_rotation: int) -> void:
	tile_next.set_tile(tile, t_rotation)


func set_type_prev(tile: GameMapTile, t_rotation: int) -> void:
	type_prev.set_tile(tile, t_rotation)


func set_type_next(tile: GameMapTile, t_rotation: int) -> void:
	type_next.set_tile(tile, t_rotation)


func toggle_radial() -> void:
	if radial.is_visible():
		hide_radial()
		show_tiles()
		show_position()
	else:
		show_radial()
		hide_tiles()
		hide_position()


func show_tiles() -> void:
	tile_animations.play("show")
	show_minimap()
	show_controls()


func hide_tiles() -> void:
	tile_animations.play("hide")
	hide_minimap()
	hide_controls()


func show_minimap() -> void:
	minimap_animations.play("show")
	if map_name_label.get_text() != "":
		map_name_wrapper.show()

func hide_minimap() -> void:
	minimap_animations.play("hide")
	map_name_wrapper.hide()


func show_radial() -> void:
	radial.show_menu()


func hide_radial() -> void:
	radial.hide_menu()


func show_picker() -> void:
	picker.show_picker()


func hide_picker() -> void:
	picker.hide_picker()


func show_position() -> void:
	position_label.show()


func hide_position() -> void:
	position_label.hide()


func close_all_popups() -> void:
	if picker.is_visible():
		hide_picker()
	if story.is_visible():
		hide_story()


func is_radial_open() -> bool:
	return radial.is_visible()


func is_popup_open() -> bool:
	if picker.is_visible():
		return true
	if story.is_visible():
		return true

	return false


func is_panel_open() -> bool:
	if radial.is_visible():
		return true
	if is_popup_open():
		return true

	return false


func set_map_name(map_name: String, skip_show: bool = false) -> void:
	map_name_label.set_text(map_name)
	picker.set_map_name(map_name)

	if map_name != "" and not skip_show:
		map_name_wrapper.show()
	else:
		map_name_wrapper.hide()


func load_minimap(map_name: String) -> void:
	minimap.remove_from_cache(map_name)
	minimap.fill_minimap(map_name)


func wipe_minimap() -> void:
	minimap.wipe()


func show_controls() -> void:
	if settings.get_option("show_controls"):
		controls.show()


func hide_controls() -> void:
	controls.hide()


func show_story() -> void:
	story.show_panel()


func hide_story() -> void:
	story.hide()
