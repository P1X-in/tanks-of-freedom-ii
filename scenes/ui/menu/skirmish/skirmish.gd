class_name SkirmishMenu
extends Control

@onready var map_list_service: GlobalMapManager = $"/root/MapManager"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"
@onready var start_button: TextureButton = $"widgets/start_button"
@onready var player_panels: Array[SkirmishPlayer] = [
	$"widgets/skirmish_player_0",
	$"widgets/skirmish_player_1",
	$"widgets/skirmish_player_2",
	$"widgets/skirmish_player_3",
]

@onready var minimap: Minimap = $"widgets/minimap"
@onready var animations: AnimationPlayer = $"animations"
@onready var turn_config: TurnConfigView = $"widgets/TurnConfig"

var hq_templates: Array[String] = [
	"modern_hq",
	"steampunk_hq",
	"futuristic_hq",
	"feudal_hq",
]

var main_menu: MainMenu
var map_name: String
var cache: Dictionary[String, Dictionary] = {}


func bind_menu(menu: MainMenu) -> void:
	main_menu = menu


func _ready() -> void:
	set_process_input(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		_on_back_button_pressed()


func show_panel(selected_map_name: String) -> void:
	animations.play("show")
	set_process_input(true)
	fill_map_data(selected_map_name)
	map_name = selected_map_name
	turn_config.reset()
	await get_tree().create_timer(0.1).timeout
	start_button.grab_focus()


func hide_panel() -> void:
	animations.play("hide")
	set_process_input(false)


func fill_map_data(fill_name: String) -> void:
	minimap.fill_minimap(fill_name)
	$"widgets/minimap/map_name/label".set_text(fill_name)
	_fill_player_panels(fill_name)


func _hide_player_panels() -> void:
	for panel: SkirmishPlayer in player_panels:
		panel.hide()
		panel._reset_labels()


func _fill_player_panels(fill_name: String) -> void:
	_hide_player_panels()

	var sides: Dictionary[String, String] = _gather_player_sides(_get_map_data(fill_name))

	var index: int = 0

	for side: String in sides:
		if index >= player_panels.size():
			continue
		player_panels[index].fill_panel(side)
		player_panels[index].show()
		index += 1


func _gather_player_sides(map_data: Dictionary[String, Variant]) -> Dictionary[String, String]:
	var sides: Dictionary[String, String] = {}
	var side: String
	var key: String

	for y: int in range(map_list_service.MAX_MAP_SIZE):
		for x: int in range(map_list_service.MAX_MAP_SIZE):
			key = str(x) + "_" + str(y)
			if map_data["tiles"].has(key):
				side = _lookup_side(Dict.map_variant(map_data["tiles"][key]))

				if side != null and side != "":
					sides[side] = side

	return sides


func _lookup_side(data: Dictionary[String, Variant]) -> String:
	if data["building"]["tile"] != null:
		if data["building"]["tile"] in hq_templates:
			return data["building"]["side"]

	return ""


func _on_start_button_pressed() -> void:
	audio.play("menu_click")

	match_setup.reset()
	match_setup.map_name = map_name
	match_setup.turn_limit = turn_config.turn_limit
	match_setup.time_limit = turn_config.time_limit

	for player: SkirmishPlayer in player_panels:
		if player.side != null and player.side != "":
			match_setup.add_player(player.side, player.ap, player.type, true, player.team)

	switcher.board()


func _on_back_button_pressed() -> void:
	audio.play("menu_back")
	main_menu.close_skirmish()


func _get_map_data(fill_name: String) -> Dictionary[String, Variant]:
	if cache.has(fill_name):
		return cache[fill_name]

	var map_data: Dictionary[String, Variant] = map_list_service.get_map_data(fill_name)

	cache[fill_name] = map_data

	return map_data
