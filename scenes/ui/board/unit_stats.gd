class_name UnitStatsView
extends Node2D


@onready var level1: Node2D = $"background/level1"
@onready var level2: Node2D = $"background/level2"
@onready var level3: Node2D = $"background/level3"
@onready var tile_highlight: TileView = $"background/tile_view"

@onready var unit_name: Label = $"background/unit_name"
@onready var hp_value: Label = $"background/hp_label/hp_value"
@onready var armour_value: Label = $"background/armour_label/armour_value"
@onready var ap_value: Label = $"background/ap_label/ap_value"
@onready var attack_value: Label = $"background/attack_label/attack_value"
@onready var level_value: Label = $"background/level_label/level_value"
@onready var kills_value: Label = $"background/kills_label/kills_value"

@onready var ab1: Node2D = $"background/abilities/ab1"
@onready var ab1_anchor: Node2D = $"background/abilities/ab1/anchor"
@onready var ab1_name: Label = $"background/abilities/ab1/label"
@onready var ab1_desc: Label = $"background/abilities/ab1/description"
@onready var ab2: Node2D = $"background/abilities/ab2"
@onready var ab2_anchor: Node2D = $"background/abilities/ab2/anchor"
@onready var ab2_name: Label = $"background/abilities/ab2/label"
@onready var ab2_desc: Label = $"background/abilities/ab2/description"
@onready var ab3: Node2D = $"background/abilities/ab3"
@onready var ab3_anchor: Node2D = $"background/abilities/ab3/anchor"
@onready var ab3_name: Label = $"background/abilities/ab3/label"
@onready var ab3_desc: Label = $"background/abilities/ab3/description"

@onready var passive_panel: Node2D = $"background/passive"
@onready var passive_name: Label = $"background/passive/label"
@onready var passive_desc: Label = $"background/passive/description"

@onready var back_button: TextureButton = $"back_button"

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

var board: GameBoard = null

var icons: Array[Node2D] = [null, null, null]


func show_panel() -> void:
	show()
	call_deferred("_back_grab_focus")


func reset_view() -> void:
	level1.hide()
	level2.hide()
	level3.hide()
	ab1.hide()
	ab2.hide()
	ab3.hide()
	passive_panel.hide()
	tile_highlight.clear()

	if icons[0] != null:
		icons[0].queue_free()
	if icons[1] != null:
		icons[1].queue_free()
	if icons[2] != null:
		icons[2].queue_free()
	icons = [null, null, null]


func bind_unit(unit: BaseUnit, tile_preview: GameMapTile, board_object: GameBoard) -> void:
	reset_view()

	var stats: Dictionary[String, Variant] = unit.get_stats_with_modifiers()

	tile_highlight.set_tile(tile_preview, 0)
	unit_name.set_text(unit.unit_name)
	hp_value.set_text(str(stats['hp']) + "/" + str(stats['max_hp']))
	armour_value.set_text(str(stats['armor']))
	ap_value.set_text(str(unit.move) + "/" + str(stats['max_move']))
	attack_value.set_text(str(stats['attack']))
	level_value.set_text(str(unit.level))
	kills_value.set_text(str(unit.kills))

	match unit.level:
		1:
			level1.show()
		2:
			level2.show()
		3:
			level3.show()
	show_active_abilities(unit, board_object)
	show_passive_ability(unit)

	if board != null:
		if board.map.model.metadata.has("allow_level_up") and not board.map.model.metadata["allow_level_up"]:
			level_value.set_text("-")


func show_active_abilities(unit: BaseUnit, board_object: GameBoard) -> void:
	if not unit.has_active_ability():
		return

	var index: int = 0

	for ability: UnitAbility in unit.active_abilities:
		if ability.is_visible(board_object):
			if index > 2:
				return
			bind_ability(index, ability, board_object)
			index += 1


func bind_ability(index: int, ability: UnitAbility, board_object: GameBoard) -> void:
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
	var descs: Array[Label] = [
		ab1_desc,
		ab2_desc,
		ab3_desc,
	]

	boxes[index].show()
	var icon: Node2D = board_object.ui.icons.get_named_icon(ability.named_icon)
	if icon != null:
		anchors[index].add_child(icon)
	icons[index] = icon
	labels[index].set_text(tr(ability.label))
	descs[index].set_text(ability.description)


func show_passive_ability(unit: BaseUnit) -> void:
	if unit.passive_ability != null:
		passive_name.set_text(unit.passive_ability.label)
		passive_desc.set_text(unit.passive_ability.description)
		passive_panel.show()

func _back_grab_focus() -> void:
	back_button.grab_focus()


func _on_back_button_pressed() -> void:
	if board != null:
		board.close_context_panel()
