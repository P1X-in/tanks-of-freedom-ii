class_name GameBoardUI
extends Control


@onready var settings: GameSettings = $"/root/Settings"
@onready var gamepad_adapter: GamepadAdapterClass = $"/root/GamepadAdapter"


# Panels
@onready var radial: RadialView = $"radial/radial"
@onready var resource: Element3DView = $"resources/coin_view"
@onready var resource_label: Label = $"resources/coin_view/label"
@onready var summary: SummaryView = $"summary/summary_view"
@onready var end_turn: EndTurnView = $"end_turn/end_turn"
@onready var end_turn_confirm: EndTurnConfirm = $"end_turn_confirm/end_turn_confirm"
@onready var start_turn: StartTurnView = $"start_turn/start_turn"
@onready var story_dialog: StoryDialogView = $"story_dialog/story_dialog"
@onready var cinematic_bars: CinematicBars = $"cinematic_bars/cinematic_bars"
@onready var unit_stats: UnitStatsView = $"unit_stats/unit_stats"
@onready var objectives: ObjectivesView = $"objectives/objectives"
@onready var ap_depleted: APDepleted = $"ap_depleted/ap_depleted"
@onready var saves: SavesView = $"saves/saves"
@onready var settings_panel: SettingsView = $"settings/settings"
@onready var controls: Control = $"controls/game"
@onready var turn_timer: TurnTimeView = $"TurnTime"

# Tile highlight
@onready var tile_highlight: TileView = $"tile_highlight/tile_view"
@onready var tile_highlight_level1: Node2D = $"tile_highlight/level1"
@onready var tile_highlight_level2: Node2D = $"tile_highlight/level2"
@onready var tile_highlight_level3: Node2D = $"tile_highlight/level3"
@onready var tile_highlight_unit_panel_hp: Label = $"tile_highlight/tile_view/hp"

# Tile highlight abilities
@onready var ab1: Node2D = $"tile_highlight/abilities/ab1"
@onready var ab1_anchor: Node2D = $"tile_highlight/abilities/ab1/anchor"
@onready var ab1_name: Label = $"tile_highlight/abilities/ab1/label"
@onready var ab1_disabled: Sprite2D = $"tile_highlight/abilities/ab1/disabled"
@onready var ab1_cd: Label = $"tile_highlight/abilities/ab1/disabled/cd"
@onready var ab2: Node2D = $"tile_highlight/abilities/ab2"
@onready var ab2_anchor: Node2D = $"tile_highlight/abilities/ab2/anchor"
@onready var ab2_name: Label = $"tile_highlight/abilities/ab2/label"
@onready var ab2_disabled: Sprite2D = $"tile_highlight/abilities/ab2/disabled"
@onready var ab2_cd: Label = $"tile_highlight/abilities/ab2/disabled/cd"
@onready var ab3: Node2D = $"tile_highlight/abilities/ab3"
@onready var ab3_anchor: Node2D = $"tile_highlight/abilities/ab3/anchor"
@onready var ab3_name: Label = $"tile_highlight/abilities/ab3/label"
@onready var ab3_disabled: Sprite2D = $"tile_highlight/abilities/ab3/disabled"
@onready var ab3_cd: Label = $"tile_highlight/abilities/ab3/disabled/cd"
var ability_icons: Array[Node2D] = [null, null, null]

# Edge pan
@onready var edge_pan_left: Control = $"edge_pan/left"
@onready var edge_pan_right: Control = $"edge_pan/right"
@onready var edge_pan_top: Control = $"edge_pan/top"
@onready var edge_pan_bottom: Control = $"edge_pan/bottom"

@onready var hover_menu: HoverMenu = $"buttons/hover_menu"


var icons: IconsFactory = IconsFactory.new()


func _ready() -> void:
	show_controls()
	settings.changed.connect(_on_settings_changed)
	turn_timer.turn_timeout.connect(turn_timer.hide)


func is_popup_open() -> bool:
	if summary.is_visible():
		return true

	if story_dialog.is_visible():
		return true

	if end_turn_confirm.is_visible():
		return true

	if unit_stats.is_visible():
		return true

	if saves.is_visible():
		return true

	if settings_panel.is_visible():
		return true

	return false


func is_panel_open() -> bool:
	if is_radial_open():
		return true
	if is_popup_open():
		return true

	return false


func is_radial_open() -> bool:
	return radial.is_visible()


func show_radial() -> void:
	radial.show_menu()


func hide_radial() -> void:
	radial.hide_menu()


func toggle_radial() -> void:
	if radial.is_visible():
		hide_radial()
	else:
		show_radial()


func update_resource_value(value: int) -> void:
	resource_label.set_text(str(value))
	if value == 0:
		resource.flash()
	else:
		resource.stop_flash()


func update_tile_highlight(tile_preview: GameMapTile) -> void:
	clear_tile_highlight()
	if cinematic_bars.is_extended:
		return

	tile_highlight.show()
	tile_highlight.set_tile(tile_preview, 0)


func update_tile_highlight_unit_panel(unit: BaseUnit, board: GameBoard) -> void:
	if cinematic_bars.is_extended:
		return
	tile_highlight_unit_panel_hp.set_text(str(unit.hp) + "/" + str(unit.max_hp))

	match unit.level:
		1:
			tile_highlight_level1.show()
		2:
			tile_highlight_level2.show()
		3:
			tile_highlight_level3.show()
	_show_active_abilities(unit, board)


func _show_active_abilities(unit: BaseUnit, board: GameBoard) -> void:
	if not unit.has_active_ability():
		return

	var index: int = 0

	for ability: UnitAbility in unit.active_abilities:
		if ability.is_visible(board):
			if index > 2:
				return
			_bind_ability(index, ability)
			index += 1


func _bind_ability(index: int, ability: UnitAbility) -> void:
	var boxes: Array[Node2D] = [
		ab1,
		ab2,
		ab3
	]
	var anchors: Array[Node2D] = [
		ab1_anchor,
		ab2_anchor,
		ab3_anchor,
	]
	var labels: Array[Label] = [
		ab1_name,
		ab2_name,
		ab3_name,
	]
	var disabled: Array[Sprite2D] = [
		ab1_disabled,
		ab2_disabled,
		ab3_disabled,
	]
	var cooldowns: Array[Label] = [
		ab1_cd,
		ab2_cd,
		ab3_cd,
	]

	boxes[index].show()
	var icon: Node2D = icons.get_named_icon(ability.named_icon)
	if icon != null:
		anchors[index].add_child(icon)
	ability_icons[index] = icon
	labels[index].set_text(ability.label)

	if ability.cd_turns_left > 0:
		disabled[index].show()
		cooldowns[index].set_text(str(ability.cd_turns_left))
	else:
		disabled[index].hide()


func update_tile_highlight_building_panel(ap_gain: int) -> void:
	tile_highlight_unit_panel_hp.set_text("+" + str(ap_gain))


func hide_resource() -> void:
	resource.hide()


func clear_tile_highlight() -> void:
	tile_highlight.clear()
	tile_highlight.hide()
	tile_highlight_level1.hide()
	tile_highlight_level2.hide()
	tile_highlight_level3.hide()
	tile_highlight_unit_panel_hp.set_text("")
	ab1.hide()
	ab2.hide()
	ab3.hide()

	if ability_icons[0] != null:
		ability_icons[0].queue_free()
	if ability_icons[1] != null:
		ability_icons[1].queue_free()
	if ability_icons[2] != null:
		ability_icons[2].queue_free()
	ability_icons = [null, null, null]


func show_summary(winner: String) -> void:
	summary.configure_winner(winner)
	summary.show()


func show_end_turn() -> void:
	ap_depleted.hide()
	end_turn.show()


func hide_end_turn() -> void:
	end_turn.hide()
	end_turn.reset()


func update_end_turn_progress(value: float) -> void:
	end_turn.set_progress(value)


func flash_start_end_card(player: String, turn: int) -> void:
	start_turn.flash(player, turn)


func show_story_dialog(text: String, actor: Dictionary[String, Variant], font_size: int = -1) -> void:
	story_dialog.set_text(text)
	story_dialog.set_actor(actor)
	story_dialog.set_font_size(font_size)
	story_dialog.show_panel()


func hide_story_dialog() -> void:
	story_dialog.hide()


func show_cinematic_bars() -> void:
	clear_tile_highlight()
	cinematic_bars.show_bars()
	hide_controls()


func hide_cinematic_bars() -> void:
	cinematic_bars.hide_bars()
	show_controls()


func are_cinematic_bars_visible() -> bool:
	return cinematic_bars.is_extended


func show_unit_stats(unit: BaseUnit, tile_preview: GameMapTile, board: GameBoard) -> void:
	unit_stats.bind_unit(unit, tile_preview, board)
	unit_stats.show_panel()
	hide_controls()


func hide_unit_stats() -> void:
	unit_stats.hide()
	show_controls()


func show_objectives() -> void:
	objectives.fade_in()


func hide_objectives() -> void:
	objectives.fade_out()


func show_saves() -> void:
	saves.show_saves(true)


func hide_saves() -> void:
	saves.hide_saves()


func show_controls() -> void:
	if settings.get_option("show_controls"):
		controls.show()


func hide_controls() -> void:
	controls.hide()


func show_settings() -> void:
	settings_panel.show_panel()
	settings_panel.hide_controls_button()
	gamepad_adapter.enable()


func hide_settings() -> void:
	settings_panel.hide_panel()
	gamepad_adapter.disable()


func _on_settings_changed(key: String, new_value: Variant) -> void:
	if key == "show_controls":
		if new_value:
			show_controls()
		else:
			hide_controls()


func start_turn_timer(seconds: int) -> void:
	turn_timer.start_timer(seconds)
	turn_timer.show()


func reset_timer() -> void:
	turn_timer.reset()
	turn_timer.hide()
