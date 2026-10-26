class_name OnlineMenu
extends BaseMenuPanel


@onready var online: OnlineService = $"/root/Online"
@onready var settings: GameSettings = $"/root/Settings"
@onready var relay: OnlineRelay = $"/root/Relay"

@onready var back_button: TextureButton = $"widgets/back_button"

@onready var register_panel: Control = $"widgets/register"
@onready var register_button: TextureButton = $"widgets/register/register_button"
@onready var register_description: Label = $"widgets/register/description"

@onready var online_panel: Control = $"widgets/online"
@onready var maps_panel: Control = $"widgets/online/maps"
@onready var maps_main: Control = $"widgets/online/maps/main"
@onready var upload_button: TextureButton = $"widgets/online/maps/main/upload_button"
@onready var download_button: TextureButton = $"widgets/online/maps/main/download_button"

@onready var maps_upload: Control = $"widgets/online/maps/upload"
@onready var confirm_upload_button: TextureButton = $"widgets/online/maps/upload/confirm_upload_button"
@onready var confirm_upload_button_label: Label = $"widgets/online/maps/upload/confirm_upload_button/label"
@onready var change_button: TextureButton = $"widgets/online/maps/upload/change_button"
@onready var upload_desc: Label = $"widgets/online/maps/upload/description"
@onready var upload_name: Label = $"widgets/online/maps/upload/name"

@onready var maps_download: Control = $"widgets/online/maps/download"
@onready var retry_download_button: TextureButton = $"widgets/online/maps/download/retry_button"
@onready var download_desc: Label = $"widgets/online/maps/download/description"
@onready var download_name: Label = $"widgets/online/maps/download/name"

@onready var online_match_nickname_input: LineEdit = $"widgets/online/maps/main/nickname"
@onready var online_match_create_button: TextureButton = $"widgets/online/maps/main/create_button"
@onready var online_match_join_code_input: LineEdit = $"widgets/online/maps/main/join_code"
@onready var online_match_join_button: TextureButton = $"widgets/online/maps/main/join_button"

@onready var online_match_connecting_panel: Control = $"widgets/online/maps/busy"

var working: bool = false

var selected_upload_map: String = ""
var selected_download_map: String = ""


func _ready() -> void:
	super._ready()
	upload_name.set_message_translation(false)
	upload_name.notification(NOTIFICATION_TRANSLATION_CHANGED)
	download_name.set_message_translation(false)
	download_name.notification(NOTIFICATION_TRANSLATION_CHANGED)

	online_match_nickname_input.set_text(settings.get_option("nickname"))
	relay.session_success.connect(_on_session_success)
	relay.connection_failed.connect(_on_connection_failed)


func _on_back_button_pressed() -> void:
	if working:
		return
	audio.play("menu_back")
	if selected_upload_map != "":
		selected_upload_map = ""
		_select_panel()
	elif selected_download_map != "":
		selected_download_map = ""
		_select_panel()
	elif online_match_connecting_panel.is_visible():
		back_button.show()
		_select_panel()
	else:
		main_menu.close_online()


func _on_register_button_pressed() -> void:
	if working:
		return

	working = true
	audio.play("menu_click")
	register_description.set_text(tr("TR_REQUESTING_PLAYER_ID"))
	register_button.hide()
	back_button.hide()

	var result: String = await online.request_player_id()

	working = false
	if result == "ok":
		register_description.set_text(tr("TR_REQUESTING_PLAYER_SUCCESS"))
		await get_tree().create_timer(2).timeout
		_select_panel()
	else:
		back_button.show()
		register_button.show()
		register_description.set_text(tr("TR_REQUESTING_PLAYER_FAIL"))
		await get_tree().create_timer(0.1).timeout
		register_button.grab_focus()


func show_panel() -> void:
	super.show_panel()
	_select_panel()


func _select_panel() -> void:
	back_button.show()
	if online.is_integrated():
		_configure_online_panel()
	else:
		_configure_registration_panel()


func _configure_online_panel() -> void:
	online_panel.show()
	register_panel.hide()
	_configure_maps_panel()


func _hide_all_subpanels() -> void:
	maps_main.hide()
	maps_upload.hide()
	maps_download.hide()
	online_match_connecting_panel.hide()


func _configure_maps_panel() -> void:
	_hide_all_subpanels()
	if selected_upload_map != null:
		_configure_maps_upload_confirm_panel()
	elif selected_download_map != null:
		_configure_maps_download_panel()
	else:
		_configure_maps_upload_panel()


func _configure_maps_upload_panel() -> void:
	maps_main.show()
	await get_tree().create_timer(0.1).timeout
	upload_button.grab_focus()


func _configure_maps_upload_confirm_panel() -> void:
	maps_upload.show()
	change_button.show()
	confirm_upload_button.show()
	upload_desc.set_text(tr("TR_SELECTED_MAP"))
	upload_name.set_text(selected_upload_map)
	confirm_upload_button_label.set_text(tr("TR_CONFIRM"))
	await get_tree().create_timer(0.1).timeout
	confirm_upload_button.grab_focus()


func _configure_maps_download_panel() -> void:
	maps_download.show()
	download_desc.set_text(tr("TR_DOWNLOADING_MAP"))
	download_name.set_text(selected_download_map)
	_on_retry_button_pressed()


func _configure_registration_panel() -> void:
	online_panel.hide()
	register_panel.show()
	register_button.show()
	register_description.set_text(tr("TR_NEED_REGISTER"))

	await get_tree().create_timer(0.1).timeout
	register_button.grab_focus()


func _show_online_connecting_panel() -> void:
	_hide_all_subpanels()
	online_match_connecting_panel.show()
	back_button.hide()


func _on_upload_button_pressed() -> void:
	audio.play("menu_click")
	main_menu.open_upload_picker()


func _on_download_button_pressed() -> void:
	audio.play("menu_click")
	main_menu.open_download_picker()
	back_button.hide()


func _on_confirm_upload_button_pressed() -> void:
	if working:
		return

	working = true
	audio.play("menu_click")
	upload_desc.set_text(tr("TR_UPLOADING_WAIT"))
	confirm_upload_button.hide()
	change_button.hide()
	back_button.hide()

	var result: String = await online.upload_map(selected_upload_map)

	working = false
	back_button.show()
	if result != "":
		upload_desc.set_text(tr("TR_UPLOADING_SUCCESS"))
		upload_name.set_text(result)
		await get_tree().create_timer(0.1).timeout
		back_button.grab_focus()
	else:
		change_button.show()
		confirm_upload_button.show()
		confirm_upload_button_label.set_text(tr("TR_RETRY"))
		upload_desc.set_text(tr("TR_UPLOADING_FAIL"))
		await get_tree().create_timer(0.1).timeout
		confirm_upload_button.grab_focus()


func _on_retry_button_pressed() -> void:
	if working:
		return

	working = true
	audio.play("menu_click")
	download_desc.set_text(tr("TR_DOWNLOADING_MAP"))
	retry_download_button.hide()
	back_button.hide()

	var result: bool = await online.download_map(selected_download_map)

	working = false
	back_button.show()

	if result:
		download_desc.set_text(tr("TR_DOWNLOADING_SUCCESS"))
		await get_tree().create_timer(0.1).timeout
		back_button.grab_focus()
	else:
		retry_download_button.show()
		download_desc.set_text(tr("TR_DOWNLOADING_FAIL"))
		await get_tree().create_timer(0.1).timeout
		retry_download_button.grab_focus()


func _on_nickname_focus_exited() -> void:
	settings.set_option("nickname", online_match_nickname_input.get_text())


func _on_create_button_pressed() -> void:
	audio.play("menu_click")
	main_menu.open_online_match_map_picker()


func _on_join_button_pressed() -> void:
	audio.play("menu_click")

	if online_match_join_code_input.get_text() == "":
		return

	working = true
	_show_online_connecting_panel()
	relay.connect_game(online_match_join_code_input.get_text())


func init_match(map_name: String) -> void:
	_show_online_connecting_panel()
	working = true
	relay.create_game(map_name)


func _on_session_success() -> void:
	working = false
	main_menu.open_online_lobby()


func _on_connection_failed() -> void:
	working = false
	back_button.show()
	_select_panel()
