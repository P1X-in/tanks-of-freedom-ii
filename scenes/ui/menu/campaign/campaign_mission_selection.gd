class_name CampaignMissionSelectionMenu
extends Control


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"

@onready var animations: AnimationPlayer = $"animations"
@onready var back_button: TextureButton = $"widgets/back_button"
@onready var select_button: TextureButton = $"widgets/select_button"
@onready var prev_button: TextureButton = $"widgets/prev_button"
@onready var next_button: TextureButton = $"widgets/next_button"
@onready var medal: Sprite2D = $"widgets/medal"

@onready var zoom_in_button: TextureButton = $"widgets/zoom_in_button"
@onready var zoom_out_button: TextureButton = $"widgets/zoom_out_button"

@onready var title: Label = $"widgets/title"
@onready var mission_anchor: Control = $"widgets/map_viewport/missions_anchor"

@onready var base_map: Sprite2D = $"widgets/map_viewport/map"
@onready var override_map: Sprite2D = $"widgets/map_viewport/map_override"

@onready var campaign_viewport: SubViewport = $"widgets/map_viewport"
@onready var campaign_camera: Camera2D = $"widgets/map_viewport/camera"

var main_menu: MainMenu

var manifest: Dictionary[String, Variant]

var mission_marker_template: PackedScene = preload("res://scenes/ui/menu/campaign/mission_marker.tscn")
var mission_markers: Array[MissionMarker] = []
var selected_mission: int = 0

var _maps_cache: Dictionary[String, Resource] = {}
var _zoom_level: float = 1.0
var _zoom_limit: float = 1.0
var _zoom_step: float  = 0.1


func bind_menu(menu: MainMenu) -> void:
	main_menu = menu


func _ready() -> void:
	set_process_input(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		_on_back_button_pressed()
	if event.is_action_pressed("ui_page_down"):
		_on_next_button_pressed(false)
		select_button.grab_focus()
	if event.is_action_pressed("ui_page_up"):
		_on_prev_button_pressed(false)
		select_button.grab_focus()


func _on_back_button_pressed() -> void:
	audio.play("menu_back")
	main_menu.close_campaign_mission_selection()


func _on_prev_button_pressed(do_grab: bool = true) -> void:
	if _is_first_mission():
		return

	audio.play("menu_click")
	_select_marker(selected_mission - 1)
	_tween_camera_to_marker(selected_mission)
	if do_grab and _is_first_mission():
		next_button.grab_focus()


func _on_next_button_pressed(do_grab: bool = true) -> void:
	if _is_last_mission():
		return

	audio.play("menu_click")
	_select_marker(selected_mission + 1)
	_tween_camera_to_marker(selected_mission)
	if do_grab and _is_last_mission():
		prev_button.grab_focus()


func _on_select_button_pressed() -> void:
	audio.play("menu_click")
	main_menu.open_campaign_mission(manifest["name"], selected_mission)


func show_panel() -> void:
	animations.play("show")
	set_process_input(true)
	await get_tree().create_timer(0.1).timeout
	select_button.grab_focus()


func hide_panel() -> void:
	animations.play("hide")
	set_process_input(false)


func load_campaign(campaign_name: String) -> void:
	clear_markers()
	manifest = campaign.get_campaign(campaign_name)

	if manifest == null:
		main_menu.close_campaign_mission_selection()
		return

	title.set_text(manifest["title"])
	_add_mission_markers(Dict.arr_dict(manifest["missions"]))
	_select_latest_mission()

	if campaign.is_campaign_complete(manifest["name"]):
		if match_setup.animate_medal:
			match_setup.animate_medal = false
			await get_tree().create_timer(0.2).timeout
			animations.play("medal")
		else:
			medal.show()
	else:
		medal.hide()

	if manifest.has("map"):
		_load_map_override(manifest["map"])
		_calculate_zoom_limit()
	else:
		_show_base_map()
		_zoom_limit = 1.0
	_set_zoom(1.0)
	_manage_zoom_buttons()


func _add_mission_markers(missions: Array[Dictionary]) -> void:
	var index: int = 1
	var marker: MissionMarker
	var campaign_progress: int = campaign.get_campaign_progress(manifest["name"])

	for mission: Dictionary in missions:
		marker = _add_mission_marker(index, Dict.map_variant(mission))
		if index <= campaign_progress:
			marker.set_complete()
		if index > campaign_progress + 1:
			marker.hide()
		index += 1


func _add_mission_marker(index: int, mission_details: Dictionary[String, Variant]) -> MissionMarker:
	var mission_marker: MissionMarker = mission_marker_template.instantiate()
	mission_markers.append(mission_marker)

	mission_marker.set_mission_title(index, mission_details["title"])
	mission_marker.set_position(Vector2(mission_details["marker"][0], mission_details["marker"][1]))
	mission_anchor.add_child(mission_marker)

	return mission_marker


func clear_markers() -> void:
	for marker: MissionMarker in mission_markers:
		marker.queue_free()
	mission_markers = []
	selected_mission = 0


func _select_latest_mission() -> void:
	if campaign.is_campaign_complete(manifest["name"]):
		_select_marker(0)
		_snap_camera_to_marker(0)
		return

	var campaign_progress: int = campaign.get_campaign_progress(manifest["name"])

	if campaign_progress > mission_markers.size():
		campaign_progress = mission_markers.size() - 1

	_select_marker(campaign_progress)
	_snap_camera_to_marker(campaign_progress)


func _select_marker(marker_no: int) -> void:
	if selected_mission != marker_no:
		mission_markers[selected_mission].hide_panel()

	selected_mission = marker_no
	mission_markers[selected_mission].show_panel()
	mission_markers[selected_mission].move_to_front()
	_manage_navigation()


func _snap_camera_to_marker(marker_no: int) -> void:
	campaign_camera.position.x = mission_markers[marker_no].position.x
	campaign_camera.position.y = mission_markers[marker_no].position.y


func _tween_camera_to_marker(marker_no: int) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(campaign_camera, "position", mission_markers[marker_no].position, 0.5)


func _manage_navigation() -> void:
	if _is_first_mission():
		prev_button.hide()
	else:
		prev_button.show()

	if _is_last_mission():
		next_button.hide()
	else:
		next_button.show()


func _is_first_mission() -> bool:
	return selected_mission == 0


func _is_last_mission() -> bool:
	var campaign_progress: int = campaign.get_campaign_progress(manifest["name"])
	return selected_mission == campaign_progress or selected_mission == mission_markers.size() - 1


func _show_base_map() -> void:
	base_map.show()
	override_map.hide()
	campaign_camera.limit_right = campaign_viewport.size.x
	campaign_camera.limit_bottom = campaign_viewport.size.y


func _load_map_override(filename: String) -> void:
	if not _maps_cache.has(filename):
		if filename.begins_with("res://"):
			_maps_cache[filename] = load(filename)
		else:
			var image: Image = Image.load_from_file(filename)
			_maps_cache[filename] = ImageTexture.create_from_image(image)
	override_map.texture = _maps_cache[filename]
	campaign_camera.limit_right = _maps_cache[filename].get_width()
	campaign_camera.limit_bottom = _maps_cache[filename].get_height()


	base_map.hide()
	override_map.show()


func _calculate_zoom_limit() -> void:
	_zoom_limit = 1.0

	var fraction_x: float = float(campaign_viewport.size.x) / float(override_map.texture.get_width())
	var fraction_y: float = float(campaign_viewport.size.y) / float(override_map.texture.get_height())
	var fraction: float = max(fraction_x, fraction_y)

	while fraction < _zoom_limit - _zoom_step:
		_zoom_limit -= _zoom_step


func _set_zoom(amount: float) -> void:
	amount = clamp(amount, _zoom_limit, 1.0)
	_zoom_level = amount
	campaign_camera.zoom.x = amount
	campaign_camera.zoom.y = amount


func _manage_zoom_buttons() -> void:
	if _zoom_level <= _zoom_limit:
		zoom_out_button.hide()
	else:
		zoom_out_button.show()

	if _zoom_level >= 1.0:
		zoom_in_button.hide()
	else:
		zoom_in_button.show()


func _on_zoom_in_button_pressed() -> void:
	if _zoom_level >= 1.0:
		return

	audio.play("menu_click")
	_set_zoom(_zoom_level + _zoom_step)
	_manage_zoom_buttons()
	if _zoom_level >= 1.0:
		zoom_out_button.grab_focus()


func _on_zoom_out_button_pressed() -> void:
	if _zoom_level <= _zoom_limit:
		return

	audio.play("menu_click")
	_set_zoom(_zoom_level - _zoom_step)
	_manage_zoom_buttons()
	if _zoom_level <= _zoom_limit:
		zoom_in_button.grab_focus()
