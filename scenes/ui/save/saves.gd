class_name SavesView
extends Node2D


const PAGE_SIZE: int = 10


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var animations: AnimationPlayer = $"animations"

@onready var save_button: TextureButton = $"widgets/save_button"
@onready var load_button: TextureButton = $"widgets/load_button"
@onready var new_save_button: TextureButton = $"widgets/new_save_button"
@onready var cancel_button: TextureButton = $"widgets/cancel_button"
@onready var next_button: TextureButton = $"widgets/list_next"
@onready var prev_button: TextureButton = $"widgets/list_prev"

@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var saves_manager: SavesManager = $"/root/SavesManager"
@onready var gamepad_adapter: GamepadAdapterClass = $"/root/GamepadAdapter"

@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"


@onready var entry_buttons: Array[SaveListEntry] = [
	$"widgets/save_list/entry0",
	$"widgets/save_list/entry1",
	$"widgets/save_list/entry2",
	$"widgets/save_list/entry3",
	$"widgets/save_list/entry4",
	$"widgets/save_list/entry5",
	$"widgets/save_list/entry6",
	$"widgets/save_list/entry7",
	$"widgets/save_list/entry8",
	$"widgets/save_list/entry9",
]

var bound_success_object: Object = null
var bound_success_method: String = ""
var bound_success_args: Array[Variant] = []

var bound_cancel_object: Object = null
var bound_cancel_method: String = ""
var bound_cancel_args: Array[Variant] = []

var board: GameBoard

var save_mode: bool = true
var current_page: int = 0
var selected_save_id: int = -1


func _ready() -> void:
	set_process_input(false)
	for button: SaveListEntry in entry_buttons:
		button.bind_method(self, "entry_button_pressed")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		execute_cancel()
	if event.is_action_pressed("ui_page_down"):
		switch_to_next_page()
		if entry_buttons[0].is_visible():
			entry_buttons[0].grab_focus()
	if event.is_action_pressed("ui_page_up"):
		switch_to_prev_page()
		if entry_buttons[0].is_visible():
			entry_buttons[0].grab_focus()


func clear_binds() -> void:
	bound_success_object = null
	bound_success_method = ""
	bound_success_args = []
	bound_cancel_object = null
	bound_cancel_method = ""
	bound_cancel_args = []


func bind_success(success_object: Object, success_method: String, success_args: Array[Variant] = []) -> void:
	bound_success_object = success_object
	bound_success_method = success_method
	bound_success_args = success_args


func bind_cancel(cancel_object: Object, cancel_method: String, cancel_args: Array[Variant] = []) -> void:
	bound_cancel_object = cancel_object
	bound_cancel_method = cancel_method
	bound_cancel_args = cancel_args


func execute_new_save() -> void:
	audio.play("menu_click")
	var save_data: Dictionary[String, Variant] = saves_manager.compile_save_data(board)
	saves_manager.add_new_save(
		save_data["map_name"],
		save_data["map_label"],
		save_data["turn_no"],
		save_data["save_data"]
	)
	current_page = 0
	refresh_current_entries_page()


func save_pressed() -> void:
	if selected_save_id == null:
		return
	audio.play("menu_click")
	save_state_to_id(selected_save_id)
	refresh_current_entries_page()


func load_pressed() -> void:
	if selected_save_id == null:
		return
	audio.play("menu_click")
	load_state_from_id(selected_save_id)


func entry_button_pressed(save_id: int, button: SaveListEntry) -> void:
	audio.play("menu_click")
	selected_save_id = save_id

	for entry_button: SaveListEntry in entry_buttons:
		if entry_button != button:
			entry_button.hide_stars()

	load_button.show()
	if save_mode:
		save_button.show()
	await get_tree().create_timer(0.1).timeout
	load_button.grab_focus()


func execute_cancel() -> void:
	audio.play("menu_back")
	if bound_cancel_object != null:
		if bound_cancel_args.size() > 0:
			bound_cancel_object.call_deferred(bound_cancel_method, bound_cancel_args)
		else:
			bound_cancel_object.call_deferred(bound_cancel_method)


func execute_success(map_name: String, context: Dictionary[String, Variant] = {}) -> void:
	audio.play("menu_click")
	if bound_success_object != null:
		var args: Array[Variant] = [] + bound_success_args

		args.append(map_name)
		args.append(context)
		bound_success_object.call_deferred(bound_success_method, args)


func show_saves(set_save_mode: bool) -> void:
	animations.play("show")
	set_process_input(true)

	save_mode = set_save_mode

	save_button.hide()
	load_button.hide()

	if save_mode:
		new_save_button.show()
	else:
		new_save_button.hide()

	refresh_current_entries_page()
	await get_tree().create_timer(0.1).timeout
	if entry_buttons[0].is_visible():
		entry_buttons[0].grab_focus()
	elif save_mode:
		new_save_button.grab_focus()
	else:
		cancel_button.grab_focus()

	gamepad_adapter.enable()


func hide_saves() -> void:
	animations.play("hide")
	set_process_input(false)
	gamepad_adapter.disable()

func refresh_current_entries_page() -> void:
	var pages_count: int = saves_manager.get_pages_count(PAGE_SIZE)

	if current_page == 0 || pages_count < 2:
		prev_button.hide()
	elif current_page > 0:
		prev_button.show()


	if current_page == pages_count - 1 || pages_count < 2:
		next_button.hide()
	elif current_page < pages_count - 1:
		next_button.show()

	selected_save_id = -1
	save_button.hide()
	load_button.hide()
	for entry_button: SaveListEntry in entry_buttons:
		entry_button.hide()
		entry_button.hide_stars()

	var entries_page: Array[Dictionary] = saves_manager.get_entries_page(current_page, PAGE_SIZE)
	var entry: Dictionary[String, Variant]

	for index: int in range(entries_page.size()):
		entry = Dict.map_variant(entries_page[index])
		entry_buttons[index].fill_data(
			entry["label"],
			entry["save_id"],
			entry["turn"],
			Dict.map_int(entry["created_at"])
		)
		entry_buttons[index].show()


func switch_to_prev_page() -> void:
	audio.play("menu_click")
	if current_page > 0:
		current_page -= 1

	refresh_current_entries_page()

	if current_page == 0:
		if next_button.is_visible():
			next_button.grab_focus()


func switch_to_next_page() -> void:
	audio.play("menu_click")
	var pages_count: int = saves_manager.get_pages_count(PAGE_SIZE)

	if current_page < pages_count - 1:
		current_page += 1

	refresh_current_entries_page()

	if current_page == pages_count - 1:
		if prev_button.is_visible():
			prev_button.grab_focus()


func save_state_to_id(save_id: int) -> void:
	var save_data: Dictionary[String, Variant] = saves_manager.compile_save_data(board)

	saves_manager.overwrite_save(
		save_data["map_name"],
		save_data["map_label"],
		save_data["turn_no"],
		save_data["save_data"],
		save_id
	)


func perform_autosave() -> void:
	var save_data: Dictionary[String, Variant] = saves_manager.compile_save_data(board)
	save_data["map_label"] = tr("TR_AUTOSAVE") + " - " + save_data["map_label"]

	saves_manager.write_autosave(
		save_data["map_name"],
		save_data["map_label"],
		save_data["turn_no"],
		save_data["save_data"]
	)


func load_state_from_id(save_id: int) -> void:
	var save_data: Dictionary[String, Variant] = saves_manager.get_save_data(str(save_id))
	match_setup.reset()

	match_setup.restore_save_id = str(save_id)
	match_setup.map_name = save_data["map_name"]
	match_setup.campaign_name = save_data["campaign_name"]
	match_setup.mission_no = save_data["mission_no"]
	match_setup.stored_setup = Dict.arr_dict(save_data["initial_setup"])
	for player: Dictionary in save_data["players"]:
		match_setup.add_player(
			player["side"],
			player["ap"],
			player["type"],
			player["alive"],
			player["team"]
		)

	gamepad_adapter.disable()
	switcher.board()
