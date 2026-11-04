class_name MapPicker
extends Node2D


const MODE_NAME: String = "name"
const MODE_SELECT: String = "select"
const MODE_BROWSE: String = "browse"

const LIST_LATEST: String = "latest"
const LIST_DOWNLOADED: String = "downloaded"

const PAGE_SIZE: int = 10


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var animations: AnimationPlayer = $"animations"

@onready var tabs_bar: Control = $"widgets/tabs"
@onready var name_group: Control = $"widgets/name"
@onready var map_name_field: LineEdit = $"widgets/name/map_name"
@onready var save_button: TextureButton = $"widgets/name/save_button"
@onready var load_button: TextureButton = $"widgets/name/load_button"
@onready var cancel_button: TextureButton = $"widgets/cancel_button"
@onready var next_button: TextureButton = $"widgets/list_next"
@onready var prev_button: TextureButton = $"widgets/list_prev"

@onready var online_bar: Control = $"widgets/online"
@onready var code_group: Control = $"widgets/code"
@onready var code_field: LineEdit = $"widgets/code/code"
@onready var download_button: TextureButton = $"widgets/code/download_button"

@onready var custom_maps_button: TextureButton = $"widgets/tabs/custom_button"

@onready var map_list_service: MapManager = $"/root/MapManager"
@onready var gamepad_adapter: GamepadAdapterClass = $"/root/GamepadAdapter"
@onready var online_service: OnlineService = $"/root/Online"


@onready var map_selection_buttons: Array[TextureButton] = [
	$"widgets/map_list/map0",
	$"widgets/map_list/map1",
	$"widgets/map_list/map2",
	$"widgets/map_list/map3",
	$"widgets/map_list/map4",
	$"widgets/map_list/map5",
	$"widgets/map_list/map6",
	$"widgets/map_list/map7",
	$"widgets/map_list/map8",
	$"widgets/map_list/map9",
]
@onready var minimap: Minimap = $"widgets/minimap"
@onready var thumb: TextureRect = $"widgets/minimap/thumb"
@onready var thumb_label: Label = $"widgets/minimap/thumb/label"

var bound_success_object: Object = null
var bound_success_method: String = ""
var bound_success_args: Array[Variant] = []

var bound_cancel_object: Object = null
var bound_cancel_method: String = ""
var bound_cancel_args: Array[Variant] = []

var operation_mode: String = "name"
var list_mode: String = ""
var current_page: int = 0

var last_online_id: int = -1
var last_focused_code: String = ""
var fetching_chunk: bool = false


func _ready() -> void:
	connect_buttons()
	set_process_input(false)
	list_mode = map_list_service.LIST_STOCK


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		execute_cancel()
	if event.is_action_pressed("ui_page_down"):
		switch_to_next_page()
		if map_selection_buttons[0].is_visible():
			map_selection_buttons[0].grab_focus()
	if event.is_action_pressed("ui_page_up"):
		switch_to_prev_page()
		if map_selection_buttons[0].is_visible():
			map_selection_buttons[0].grab_focus()


func set_name_mode() -> void:
	operation_mode = MODE_NAME
	name_group.show()
	code_group.hide()
	online_bar.hide()


func set_select_mode() -> void:
	operation_mode = MODE_SELECT
	name_group.hide()
	code_group.hide()
	online_bar.hide()


func set_browse_mode() -> void:
	operation_mode = MODE_BROWSE
	list_mode = LIST_LATEST
	current_page = 0
	manage_pagination_buttons(0)
	name_group.hide()
	code_group.show()
	online_bar.show()
	tabs_bar.hide()
	minimap.wipe()
	online_service.set_api_version(2)


func set_browse_v1_mode() -> void:
	set_browse_mode()
	online_service.set_api_version(1)


func lock_tab_bar(select_mode: String = "") -> void:
	if select_mode != null and select_mode != "":
		list_mode = select_mode
	else:
		list_mode = map_list_service.LIST_CUSTOM
	tabs_bar.hide()


func lock_custom_maps() -> void:
	list_mode = map_list_service.LIST_STOCK
	custom_maps_button.hide()


func lock_tab_bar_downloaded() -> void:
	lock_tab_bar(map_list_service.LIST_DOWNLOADED)


func unlock_tab_bar() -> void:
	custom_maps_button.show()
	tabs_bar.show()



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


func execute_success(map_name: String, context: String) -> void:
	audio.play("menu_click")
	if bound_success_object != null:
		var args: Array[Variant] = [] + bound_success_args

		args.append(map_name)
		args.append(context)
		bound_success_object.call_deferred(bound_success_method, args)


func execute_load() -> void:
	audio.play("menu_click")
	var map_name: String = map_name_field.get_text()

	if map_name == "" || map_name == null:
		return

	if not map_list_service.map_exists(map_name):
		return

	execute_success(map_name, "load")


func execute_save() -> void:
	audio.play("menu_click")
	var map_name: String = map_name_field.get_text()

	if map_name == "" || map_name == null:
		return

	execute_success(map_name, "save")


func execute_cancel() -> void:
	audio.play("menu_back")
	if bound_cancel_object != null:
		if bound_cancel_args.size() > 0:
			bound_cancel_object.call_deferred(bound_cancel_method, bound_cancel_args)
		else:
			bound_cancel_object.call_deferred(bound_cancel_method)


func show_picker() -> void:
	animations.play("show")
	set_process_input(true)

	last_online_id = -1
	online_service.clear_cache()
	thumb.hide()
	minimap.wipe()

	if operation_mode == MODE_BROWSE:
		refresh_online_maps_page()
	else:
		refresh_current_maps_page()
	await get_tree().create_timer(0.1).timeout
	if map_selection_buttons[0].is_visible():
		map_selection_buttons[0].grab_focus()
	elif name_group.is_visible():
		save_button.grab_focus()
	elif operation_mode == MODE_BROWSE:
		code_field.grab_focus()
	else:
		cancel_button.grab_focus()

	gamepad_adapter.enable()


func hide_picker() -> void:
	animations.play("hide")
	set_process_input(false)
	gamepad_adapter.disable()


func set_map_name(map_name: String) -> void:
	map_name_field.set_text(map_name)
	_on_map_name_text_changed(map_name)


func set_code(code: String) -> void:
	code_field.set_text(code)


func refresh_online_maps_page() -> void:
	for map_button: TextureButton in map_selection_buttons:
		map_button.hide()
	thumb.hide()

	if list_mode == LIST_DOWNLOADED and not  online_service.maps.listing_end:
		await online_service.fetch_top_downloads()

	if last_online_id == -1:
		await _fetch_next_online_page()

	var pages_count: int = online_service.get_pages_count(PAGE_SIZE)
	if current_page >= pages_count - 2:
		await _fetch_next_online_page()

	manage_pagination_buttons(pages_count)
	var maps_page: Array[Dictionary] = online_service.get_maps_page(current_page, PAGE_SIZE)
	var map_details: Dictionary[String, Variant]
	for index: int in range(maps_page.size()):
		map_details = Dict.map_variant(maps_page[index])
		map_selection_buttons[index].fill_data(map_details["name"], map_details["code"], map_details["downloads"])
		map_selection_buttons[index].show()
		online_service.fetch_thumbnail(map_details["code"])


func refresh_current_maps_page() -> void:
	var pages_count: int = map_list_service.get_pages_count(list_mode, PAGE_SIZE)

	manage_pagination_buttons(pages_count)
	for map_button: TextureButton in map_selection_buttons:
		map_button.hide()

	var maps_page: Array[String]  = map_list_service.get_maps_page(list_mode, current_page, PAGE_SIZE)
	var map_details: Dictionary[String, Variant]

	for index: int in range(maps_page.size()):
		map_details = map_list_service.get_map_details(maps_page[index])
		map_selection_buttons[index].fill_data(map_details["name"], map_details["online_id"])
		map_selection_buttons[index].show()


func manage_pagination_buttons(pages_count: int) -> void:
	if current_page == 0 || pages_count < 2:
		prev_button.hide()
	elif current_page > 0:
		prev_button.show()

	if current_page == pages_count - 1 || pages_count < 2:
		next_button.hide()
	elif current_page < pages_count - 1:
		next_button.show()


func switch_to_prev_page() -> void:
	audio.play("menu_click")
	if current_page > 0:
		current_page -= 1

	if operation_mode == MODE_BROWSE:
		refresh_online_maps_page()
	else:
		refresh_current_maps_page()

	if current_page == 0:
		if next_button.is_visible():
			next_button.grab_focus()


func switch_to_next_page() -> void:
	audio.play("menu_click")
	var pages_count: int
	if operation_mode == MODE_BROWSE:
		pages_count = online_service.get_pages_count(PAGE_SIZE)
	else:
		pages_count = map_list_service.get_pages_count(list_mode, PAGE_SIZE)

	if current_page < pages_count - 1:
		current_page += 1

	if operation_mode == MODE_BROWSE:
		refresh_online_maps_page()
	else:
		refresh_current_maps_page()

	if current_page == pages_count - 1:
		if prev_button.is_visible():
			prev_button.grab_focus()


func map_button_pressed(map_name: String) -> void:
	audio.play("menu_click")
	if operation_mode == MODE_NAME:
		set_map_name(map_name)
		load_button.grab_focus()
	elif operation_mode == MODE_SELECT:
		execute_success(map_name, "select")
	elif operation_mode == MODE_BROWSE:
		set_code(map_name)
		download_button.grab_focus()


func map_button_focused(map_name: String) -> void:
	if operation_mode == MODE_BROWSE:
		last_focused_code = map_name
		thumb.show()
		thumb_label.show()
		var image: Dictionary[String, Variant] = await online_service.fetch_thumbnail(map_name)
		if last_focused_code == image["code"] and image["image"] != null:
			thumb_label.hide()
			thumb.texture = image["image"]
	else:
		thumb.hide()
		minimap.fill_minimap(map_name)


func connect_buttons() -> void:
	cancel_button.connect("pressed", Callable(self, "execute_cancel"))

	save_button.connect("pressed", Callable(self, "execute_save"))
	load_button.connect("pressed", Callable(self, "execute_load"))

	next_button.connect("pressed", Callable(self, "switch_to_next_page"))
	prev_button.connect("pressed", Callable(self, "switch_to_prev_page"))

	for button: TextureButton in map_selection_buttons:
		button.bind_method(self, "map_button_pressed")
		button.bind_focus(self, "map_button_focused")


func _on_map_name_text_changed(new_text: String) -> void:
	save_button.set_disabled(map_list_service.is_reserved_name(new_text))


func _fetch_next_online_page() -> void:
	if online_service.maps.listing_end:
		return
	if fetching_chunk:
		return
	fetching_chunk = true

	var result: int = await online_service.fetch_listing_chunk(last_online_id)

	fetching_chunk = false
	last_online_id = result
	var pages_count: int = online_service.get_pages_count(PAGE_SIZE)
	manage_pagination_buttons(pages_count)


func _on_stock_button_pressed() -> void:
	audio.play("menu_click")
	list_mode = map_list_service.LIST_STOCK
	current_page = 0
	refresh_current_maps_page()


func _on_custom_button_pressed() -> void:
	audio.play("menu_click")
	list_mode = map_list_service.LIST_CUSTOM
	current_page = 0
	refresh_current_maps_page()


func _on_downloaded_button_pressed() -> void:
	audio.play("menu_click")
	list_mode = map_list_service.LIST_DOWNLOADED
	current_page = 0
	refresh_current_maps_page()


func _on_latest_button_pressed() -> void:
	audio.play("menu_click")
	if list_mode == LIST_LATEST:
		return
	list_mode = LIST_LATEST
	current_page = 0
	manage_pagination_buttons(0)
	last_online_id = -1
	online_service.clear_cache()
	refresh_online_maps_page()


func _on_top_button_pressed() -> void:
	if list_mode == LIST_DOWNLOADED:
		return
	list_mode = LIST_DOWNLOADED
	current_page = 0
	manage_pagination_buttons(0)
	last_online_id = -1
	online_service.clear_cache()
	refresh_online_maps_page()


func _on_download_button_pressed() -> void:
	audio.play("menu_click")
	var code: String = code_field.get_text()

	if code == "" || code == null:
		return

	execute_success(code, "download")
