class_name MainMenu
extends Node3D


@onready var map: GameMap = $"map"
@onready var ui: MainMenuUI = $"ui"
@onready var cart: PathFollow3D = $"map/path/cart"
@onready var animations: AnimationPlayer = $"animations"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var gamepad_adapter: GamepadAdapter = $"/root/GamepadAdapter"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"
@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var settings: GameSettings = $"/root/Settings"
@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"

const MENU_TIMEOUT: float = 0.2

var camera_reparented: bool = false


func _ready() -> void:
	map.loader.load_map_file("main_menu_bg")
	_setup_camera()
	map.hide_tile_box()

	audio.master_switch = true
	gamepad_adapter.enable()
	ui.bind_menu(self)

	if not switcher.intro_played and settings.get_option("show_intro"):
		call_deferred("_start_intro")
	else:
		call_deferred("_intro_finished")


func _setup_camera() -> void:
	map.camera.paused = true

	map.camera.set_position(Vector3(220, 4.05, 196))
	map.camera.camera_mode = map.camera.MODE_FREE
	map.camera.camera_lens.make_current()
	map.camera.camera_lens.set_position(Vector3(0, 0, 20))
	map.camera.camera_pivot.set_rotation_degrees(Vector3(0, 0, 0))
	map.camera.camera_arm.set_rotation_degrees(Vector3(-20, 0, 0))


func _start_intro() -> void:
	switcher.intro_played = true
	$"ui/logo".hide()
	if not camera_reparented:
		camera_reparented = true
		map.remove_child(map.camera)
		cart.add_child(map.camera)
		map.camera.set_position(Vector3(0, 0, 0))
		#map.camera.camera_pivot.set_rotation_degrees(Vector3(0, 180, 0))
		map.camera.camera_lens.set_fov(90)
	if settings.get_option("is_steamdeck"):
		await get_tree().create_timer(1).timeout
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	audio.track("intro")
	animations.play("path")
	map.camera.animations.play("fov")


func _camera_arrived() -> void:
	pass


func _intro_music_finished() -> void:
	audio.stop()


func _intro_finished() -> void:
	switcher.intro_played = true
	$"ui/logo".show()
	audio.track("menu")
	if not match_setup.campaign_win:
		ui.show_menu()

	if match_setup.campaign_win:
		reopen_campaign_mission_selection_after_win()


func open_picker() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.set_select_mode()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_picker")
	ui.picker.bind_success(self, "handle_picker_output")


func close_picker() -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func handle_picker_output(args: Array[Variant]) -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_skirmish(args[0])


func close_skirmish() -> void:
	ui.hide_skirmish()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_picker()


func open_settings() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_settings()


func close_settings() -> void:
	ui.hide_settings()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func open_campaign_selection() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_campaign_selection(true)


func close_campaign_selection() -> void:
	ui.hide_campaign_selection()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func open_campaign_mission_selection(campaign_name: String = "") -> void:
	ui.hide_campaign_selection()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_campaign_mission_selection(campaign_name)


func close_campaign_mission_selection() -> void:
	ui.hide_campaign_mission_selection()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_campaign_selection()


func open_campaign_mission(campaign_name: String, mission_no: int) -> void:
	ui.hide_campaign_mission_selection()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_campaign_mission(campaign_name, mission_no)


func close_campaign_mission() -> void:
	ui.hide_campaign_mission()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_campaign_mission_selection()


func reopen_campaign_mission_selection_after_win() -> void:
	match_setup.campaign_win = false
	ui.hide_menu()
	ui.campaign_selection.show_first_page()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	if campaign.is_campaign_complete(match_setup.campaign_name):
		ui.show_campaign_mission_selection(match_setup.campaign_name)
	else:
		ui.campaign_mission_selection.load_campaign(match_setup.campaign_name)
		if match_setup.has_won:
			ui.show_campaign_mission(match_setup.campaign_name, match_setup.mission_no + 1)
		else:
			ui.show_campaign_mission(match_setup.campaign_name, match_setup.mission_no)


func open_controls() -> void:
	ui.hide_settings()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_controls()


func close_controls() -> void:
	ui.hide_controls()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_settings()


func open_saves() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_saves()

	ui.saves.bind_cancel(self, "close_saves")


func close_saves() -> void:
	ui.hide_saves()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func open_online() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_online()


func close_online() -> void:
	ui.hide_online()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func open_upload_picker() -> void:
	ui.hide_online()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.set_select_mode()
	ui.picker.lock_tab_bar()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_upload_picker")
	ui.picker.bind_success(self, "handle_upload_output")


func close_upload_picker() -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.show_online()


func handle_upload_output(args: Array[Variant]) -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.online.selected_upload_map = args[0]
	ui.show_online()


func open_download_picker() -> void:
	ui.hide_online()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.set_browse_mode()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_download_picker")
	ui.picker.bind_success(self, "handle_download_output")


func close_download_picker() -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.picker.list_mode = ui.picker.map_list_service.LIST_STOCK
	ui.picker.current_page = 0
	ui.online.selected_download_map = null
	ui.show_online()


func handle_download_output(args: Array[Variant]) -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.picker.list_mode = ui.picker.map_list_service.LIST_STOCK
	ui.picker.current_page = 0
	ui.online.selected_download_map = args[0]
	ui.show_online()


func open_multiplayer() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_multiplayer()


func close_multiplayer() -> void:
	ui.hide_multiplayer()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func open_multiplayer_picker() -> void:
	ui.hide_multiplayer()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.set_select_mode()
	ui.picker.lock_custom_maps()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_multiplayer_picker")
	ui.picker.bind_success(self, "handle_multiplayer_picker_output")


func close_multiplayer_picker() -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.show_multiplayer()


func handle_multiplayer_picker_output(args: Array[Variant]) -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	var error: Error = multiplayer_srv.create_game(args[0])
	if error:
		ui.show_multiplayer()
		return
	ui.show_multiplayer_lobby()


func open_multiplayer_lobby() -> void:
	ui.hide_multiplayer()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_multiplayer_lobby()


func close_multiplayer_lobby() -> void:
	ui.hide_multiplayer_lobby()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_multiplayer()


func open_online_match_map_picker() -> void:
	ui.hide_online()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.set_select_mode()
	ui.picker.lock_custom_maps()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_online_match_map_picker")
	ui.picker.bind_success(self, "handle_online_match_map_picker_output")


func close_online_match_map_picker() -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.show_online()


func handle_online_match_map_picker_output(args: Array[Variant]) -> void:
	ui.hide_picker()
	gamepad_adapter.enable()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.picker.unlock_tab_bar()
	ui.show_online()
	ui.online.init_match(args[0])


func open_online_lobby() -> void:
	ui.hide_online()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_online_lobby()


func close_online_lobby() -> void:
	ui.hide_online_lobby()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_online()


func open_credits() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_credits()


func close_credits() -> void:
	ui.hide_credits()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()


func open_changelog() -> void:
	ui.hide_menu()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_changelog()


func close_changelog() -> void:
	ui.hide_changelog()
	await get_tree().create_timer(MENU_TIMEOUT).timeout
	ui.show_menu()
