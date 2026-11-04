class_name StoryEditor
extends Node2D


signal picker_requested(context: Dictionary[String, Variant])


var editor: MapEditor

@onready var map_settings_button: TextureButton = $"widgets/tabs/map_settings_button"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

@onready var map_settings_panel: MapSettinsPanel = $"widgets/panels/MapSettings"
@onready var triggers_panel: TriggersPanel = $"widgets/panels/Triggers"
@onready var stories_panel: StoriesPanel = $"widgets/panels/Stories"

@onready var picker_panel: StoryElementPicker = $"widgets/panels/StoryElementPicker"


func _ready() -> void:
	map_settings_panel.picker_requested.connect(_on_picker_requested)
	triggers_panel.picker_requested.connect(_on_picker_requested)
	stories_panel.picker_requested.connect(_on_picker_requested)
	picker_panel.value_selected.connect(_on_picker_value_selected)
	_switch_to_panel(map_settings_panel)


func show_panel() -> void:
	show()
	map_settings_button.grab_focus()


func _switch_to_panel(panel: Node) -> void:
	map_settings_panel.hide()
	triggers_panel.hide()
	stories_panel.hide()
	picker_panel.hide()
	panel.show_panel()


func ingest_map_data(metadata: Dictionary[String, Variant], triggers: Dictionary[String, Dictionary], stories: Dictionary[String, Array]) -> void:
	map_settings_panel.ingest_metadata(metadata)
	triggers_panel.ingest_triggers_data(triggers)
	stories_panel.ingest_stories_data(stories)


func fill_metadata(metadata: Dictionary[String, Variant]) -> Dictionary[String, Variant]:
	return map_settings_panel.fill_metadata(metadata)


func compile_triggers() -> Dictionary[String, Dictionary]:
	return triggers_panel.compile_triggers_data()


func compile_stories() -> Dictionary[String, Array]:
	return stories_panel.compile_stories_data()


func _on_map_settings_button_pressed() -> void:
	audio.play("menu_click")
	_switch_to_panel(map_settings_panel)


func _on_triggers_button_pressed() -> void:
	audio.play("menu_click")
	_switch_to_panel(triggers_panel)


func _on_stories_button_pressed() -> void:
	audio.play("menu_click")
	_switch_to_panel(stories_panel)


func _on_back_button_pressed() -> void:
	audio.play("menu_back")
	if picker_panel.is_visible():
		if picker_panel.picker_context["tab"] == "triggers":
			_switch_to_panel(triggers_panel)
		if picker_panel.picker_context["tab"] == "stories":
			_switch_to_panel(stories_panel)
		return
	if stories_panel.is_visible():
		if stories_panel._on_back_button_pressed():
			return
	if editor != null:
		editor.close_story()


func _on_picker_requested(context: Dictionary[String, Variant]) -> void:
	var elements: Array[String] = []
	if context["type"] == "position":
		picker_requested.emit(context)
	else:
		if context["type"] == "trigger":
			picker_panel.load_list(triggers_panel._get_sorted_trigger_names(), context)
		if context["type"] == "story":
			picker_panel.load_list(stories_panel._get_sorted_stories_names(), context)
		if context["type"] == "unit_type":
			picker_panel.load_list(
				editor.map.templates._unit_templates.keys() + editor.map.templates._hero_templates.keys(),
				context
			)
		if context["type"] == "side":
			picker_panel.load_list(
				editor.map.templates.side_materials.keys(),
				context
			)
		if context["type"] == "portrait":
			elements = editor.map.templates._unit_templates.keys()
			elements += editor.map.templates._hero_templates.keys()
			elements += editor.map.templates._building_templates.keys()
			picker_panel.load_list(
				elements,
				context
			)
		if context["type"] == "sound":
			picker_panel.load_list(
				editor.audio.samples.keys(),
				context
			)
		if context["type"] == "tile_type":
			picker_panel.load_list(
				["decoration","damage","frame","terrain","ground","building"],
				context
			)
		if context["type"] == "template":
			if context["tile_type"] == "decoration":
				picker_panel.load_list(
					editor.map.templates._decoration_templates.keys() + editor.map.templates._special_templates.keys(),
					context
				)
			if context["tile_type"] == "damage":
				picker_panel.load_list(
					editor.map.templates._damage_templates.keys(),
					context
				)
			if context["tile_type"] == "frame":
				picker_panel.load_list(
					editor.map.templates._frame_templates.keys(),
					context
				)
			if context["tile_type"] == "terrain":
				elements = editor.map.templates._city_templates.keys()
				elements += editor.map.templates._city_decoration_templates.keys()
				elements += editor.map.templates._wall_templates.keys()
				elements += editor.map.templates._railway_templates.keys()
				elements += editor.map.templates._nature_templates.keys()
				picker_panel.load_list(
					elements,
					context
				)
			if context["tile_type"] == "ground":
				picker_panel.load_list(
					editor.map.templates._ground_templates.keys(),
					context
				)
			if context["tile_type"] == "building":
				picker_panel.load_list(
					editor.map.templates._building_templates.keys(),
					context
				)
			if context["tile_type"] not in ["decoration","damage","frame","terrain","ground","building"]:
				elements = editor.map.templates._ground_templates.keys()
				elements += editor.map.templates._damage_templates.keys()
				elements += editor.map.templates._frame_templates.keys()
				elements += editor.map.templates._decoration_templates.keys()
				elements += editor.map.templates._railway_templates.keys()
				elements += editor.map.templates._city_decoration_templates.keys()
				elements += editor.map.templates._city_templates.keys()
				elements += editor.map.templates._damaged_city_templates.keys()
				elements += editor.map.templates._wall_templates.keys()
				elements += editor.map.templates._nature_templates.keys()
				elements += editor.map.templates._special_templates.keys()
				picker_panel.load_list(
					elements,
					context
				)
		_switch_to_panel(picker_panel)


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	if context["tab"] == "settings":
		map_settings_panel._handle_picker_response(response, context)
		_switch_to_panel(map_settings_panel)
	if context["tab"] == "triggers":
		triggers_panel._handle_picker_response(response, context)
		_switch_to_panel(triggers_panel)
	if context["tab"] == "stories":
		stories_panel._handle_picker_response(response, context)
		_switch_to_panel(stories_panel)


func _on_picker_value_selected(response: Variant, context: Dictionary[String, Variant]) -> void:
	_handle_picker_response(response, context)
