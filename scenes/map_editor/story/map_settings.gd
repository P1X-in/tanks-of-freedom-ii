class_name MapSettinsPanel
extends Control


signal picker_requested(context: Dictionary[String, Variant])


@onready var skip_initial_hq_cam_label: Label = $"skip_initial_hq_cam/skip_initial_hq_cam_toggle/label"
@onready var initial_cam_pos_x: LineEdit = $"initial_cam_position/x"
@onready var initial_cam_pos_y: LineEdit = $"initial_cam_position/y"
@onready var track_label: Label = $"track/track_button/label"
@onready var allow_level_up_label: Label = $"allow_level_up/allow_level_up_toggle/label"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

var skip_initial_hq_cam: bool = false
var initial_cam_pos: Array[int] = []
var track: String = ""
var allow_level_up: bool = true


const tracks: Array[String] = [
	"soundtrack_1",
	"soundtrack_2",
	"soundtrack_3",
	"soundtrack_4",
	"soundtrack_5",
	"soundtrack_6",
]


func show_panel() -> void:
	show()
	_update_skip_initial_hq_cam_label()
	_update_initial_cam_pos_inputs()
	_update_track_label()
	_update_allow_level_up_label()


func ingest_metadata(metadata: Dictionary[String, Variant]) -> void:
	if metadata.has("skip_initial_hq_cam"):
		skip_initial_hq_cam = metadata["skip_initial_hq_cam"]
	else:
		skip_initial_hq_cam = false
	_update_skip_initial_hq_cam_label()

	if metadata.has("initial_cam_pos"):
		initial_cam_pos = Dict.arr_int(metadata["initial_cam_pos"])
	else:
		initial_cam_pos = []
	_update_initial_cam_pos_inputs()

	if metadata.has("track"):
		track = metadata["track"]
	else:
		track = ""
	_update_track_label()

	if metadata.has("allow_level_up"):
		allow_level_up = metadata["allow_level_up"]
	else:
		allow_level_up = true
	_update_allow_level_up_label()


func fill_metadata(metadata: Dictionary[String, Variant]) -> Dictionary[String, Variant]:
	if skip_initial_hq_cam:
		metadata["skip_initial_hq_cam"] = skip_initial_hq_cam
	else:
		metadata.erase("skip_initial_hq_cam")

	if initial_cam_pos != null and not initial_cam_pos.is_empty():
		metadata["initial_cam_pos"] = initial_cam_pos
	else:
		metadata.erase("initial_cam_pos")

	if track:
		metadata["track"] = track
	else:
		metadata.erase("track")

	if not allow_level_up:
		metadata["allow_level_up"] = allow_level_up
	else:
		metadata.erase("allow_level_up")

	return metadata


func _update_skip_initial_hq_cam_label() -> void:
	if skip_initial_hq_cam:
		skip_initial_hq_cam_label.set_text("TR_ON")
	else:
		skip_initial_hq_cam_label.set_text("TR_OFF")


func _update_allow_level_up_label() -> void:
	if allow_level_up:
		allow_level_up_label.set_text("TR_ON")
	else:
		allow_level_up_label.set_text("TR_OFF")


func _update_initial_cam_pos_inputs() -> void:
	if not initial_cam_pos.is_empty():
		initial_cam_pos_x.set_text(str(initial_cam_pos[0]))
		initial_cam_pos_y.set_text(str(initial_cam_pos[1]))
	else:
		initial_cam_pos_x.set_text("")
		initial_cam_pos_y.set_text("")


func _update_track_label() -> void:
	if track != "" and track != null:
		track_label.set_text(track)
	else:
		track_label.set_text("TR_RANDOM")


func _on_skip_initial_hq_cam_toggle_pressed() -> void:
	audio.play("menu_click")
	skip_initial_hq_cam = not skip_initial_hq_cam
	_update_skip_initial_hq_cam_label()


func _on_track_button_pressed() -> void:
	audio.play("menu_click")
	if track == null or track == "":
		track = tracks[0]
	else:
		var index: int = tracks.find(track)
		if index < 0:
			track = ""
			return

		if (index + 1) < tracks.size():
			track = tracks[index + 1]
		else:
			track = ""
	_update_track_label()


func _on_text_changed(_new_text: String) -> void:
	var x: String = initial_cam_pos_x.get_text()
	var y: String = initial_cam_pos_y.get_text()

	if x != null and x != "" and y != null and y != "":
		initial_cam_pos = [int(x), int(y)]
	else:
		initial_cam_pos = []


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")
	picker_requested.emit(Dict.map_variant({
		"tab": "settings",
		"type": "position",
		"position": initial_cam_pos
	}))


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	if context["type"] == "position":
		initial_cam_pos = [response.x, response.y]
		_update_initial_cam_pos_inputs()


func _on_allow_level_up_toggle_pressed() -> void:
	audio.play("menu_click")
	allow_level_up = not allow_level_up
	_update_allow_level_up_label()
