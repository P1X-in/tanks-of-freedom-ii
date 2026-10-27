class_name GameCamera
extends Node3D


const DEADZONE: float = 0.2
const MOVEMENT_AXIS_X: JoyAxis = JOY_AXIS_LEFT_X
const MOVEMENT_AXIS_Y: JoyAxis = JOY_AXIS_LEFT_Y
const CAMERA_AXIS_X: JoyAxis = JOY_AXIS_RIGHT_X
const CAMERA_AXIS_Y: JoyAxis = JOY_AXIS_RIGHT_Y
const CAMERA_AXIS_ZOOM_IN: JoyAxis = JOY_AXIS_TRIGGER_RIGHT
const CAMERA_AXIS_ZOOM_OUT: JoyAxis = JOY_AXIS_TRIGGER_LEFT
const SHAKE_MAX_MAGNITUDE: float = 0.5
const MOUSE_MOVE_THRESHOLD: int = 16


const MODE_FREE: String = "FREE"
const MODE_TOF: String = "TOF"
const MODE_AW: String = "AW"

@onready var animations: AnimationPlayer = $"animations"

@export var device_id: int = 0
@export var rotate_speed: int = 100
@export var zoom_speed: int = 20
@export var move_speed : int = 50
@export var mouse_zoom_step: float = 2.0
@export var camera_auto_pan_follow_speed: float = 9.0
@export var camera_auto_pan_speed_modifier: float = 1.5
@export var camera_min_deg: int = -70
@export var camera_max_deg: int = -15
@export var camera_distance_min: int = 5
@export var camera_distance_max: int = 35

@export var tof_camera_distance_min: int = 25
@export var tof_camera_distance_max: int = 50

@export var aw_camera_distance_min: int = 25
@export var aw_camera_distance_max: int = 50

@export var camera_space_size: int = 100

@export var pan_speed: int= 20

var camera_mode: String = "TOF"

var camera_pivot: Node3D
var camera_arm: Node3D
var camera_lens: Camera3D
var camera_tof: Camera3D
var camera_aw: Camera3D

var camera_angle_y: float = 0
var _camera_angle_y: float = 0

var camera_angle_x: float = 0
var _camera_angle_x: float = 0

var camera_distance: float = 0
var _camera_distance: float = 0

var tof_camera_distance: float = 0
var _tof_camera_distance: float = 0

var aw_camera_distance: float = 0
var _aw_camera_distance: float = 0

var paused: bool = false
var ai_operated: bool = false
var script_operated: bool = false

var reset_stick: bool = false

var camera_start: Vector2
var camera_destination: Vector2 = Vector2(-1, -1)
var camera_transit_time: float = 0.0
var camera_in_transit: bool = false
var camera_zoom_start: float
var camera_tof_zoom_start: float
var camera_aw_zoom_start: float
var camera_zoom_fraction: float = -1.0

var shakes_left: int = 0
var last_shake_time: float = 0

var snap_tile_box_to_camera: bool = true
var mouse_drag: bool = false
var mouse_click_position: Vector2 = Vector2(-1, -1)

var camera_pan: Vector2 = Vector2(0, 0)
var _last_used_blur_magnitude: float = 0

@onready var settings: GameSettings = $"/root/Settings"


func _ready() -> void:
	randomize()
	settings.changed.connect(_settings_changed)
	camera_pivot = $"pivot"
	camera_arm = $"pivot/arm"
	camera_lens = $"pivot/arm/lens"
	camera_tof = $"tof_pivot/tof_arm/tof_style_camera"
	camera_aw = $"aw_pivot/aw_arm/aw_style_camera"

	var pivot_rotation: Vector3 = camera_pivot.get_rotation_degrees()
	camera_angle_y = pivot_rotation.y
	_camera_angle_y = pivot_rotation.y

	pivot_rotation = camera_arm.get_rotation_degrees()
	camera_angle_x = pivot_rotation.x
	_camera_angle_x = pivot_rotation.x

	pivot_rotation = camera_lens.get_position()
	camera_distance = pivot_rotation.z
	_camera_distance = pivot_rotation.z

	pivot_rotation = camera_tof.get_position()
	tof_camera_distance = pivot_rotation.z
	_tof_camera_distance = pivot_rotation.z

	pivot_rotation = camera_aw.get_position()
	aw_camera_distance = pivot_rotation.z
	_aw_camera_distance = pivot_rotation.z

	switch_to_camera_style(settings.get_option("def_cam_st"))
	_set_near_blur(0)
	_settings_changed("tilt_shift_enabled", Settings.get_option("tilt_shift_enabled"))


func _input(event: InputEvent) -> void:
	if not get_window().has_focus():
		return

	if paused:
		return

	if event.is_action_pressed("switch_camera"):
		switch_camera()
	if event.is_action_pressed("mouse_zoom_in"):
		_mouse_zoom_in()
	if event.is_action_pressed("mouse_zoom_out"):
		_mouse_zoom_out()

	if camera_in_transit or ai_operated or script_operated:
		return

	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE]:
		if event.pressed:
			mouse_click_position = event.position
		else:
			mouse_click_position = Vector2(-1, -1)
	elif event is InputEventMouseMotion:
		if mouse_click_position != null and mouse_click_position != Vector2(-1, -1):
			if event.position.distance_squared_to(mouse_click_position) > MOUSE_MOVE_THRESHOLD:
				mouse_drag = true
		else:
			mouse_drag = false

		if mouse_drag:
			_mouse_shift_camera(event.relative)
	elif event is InputEventPanGesture:
		_mouse_shift_camera(event.delta * pan_speed)
	elif event is InputEventMagnifyGesture:
		var zoom_steps: int = int((event.factor - 1) * 100)
		_mouse_zoom(mouse_zoom_step * zoom_steps)


func _process(delta: float) -> void:
	if paused:
		return

	if camera_destination != null and camera_destination != Vector2(-1, -1):
		pan_camera(delta)

	if camera_angle_y != _camera_angle_y:
		_camera_angle_y = camera_angle_y

		camera_pivot.set_rotation_degrees(Vector3(0, _camera_angle_y, 0))

	if camera_angle_x != _camera_angle_x:
		_camera_angle_x = camera_angle_x

		camera_arm.set_rotation_degrees(Vector3(_camera_angle_x, 0, 0))

	if camera_distance != _camera_distance:
		_camera_distance = camera_distance

		camera_lens.set_position(Vector3(0, 0, _camera_distance))

	if tof_camera_distance != _tof_camera_distance:
		_tof_camera_distance = tof_camera_distance

		camera_tof.set_position(Vector3(0, 0, _tof_camera_distance))
		camera_tof.set_size(0.8 * _tof_camera_distance)
		_set_near_blur(_tof_camera_distance)

	if aw_camera_distance != _aw_camera_distance:
		_aw_camera_distance = aw_camera_distance

		camera_aw.set_position(Vector3(0, 0, _aw_camera_distance))
		camera_aw.set_size(0.8 * _aw_camera_distance)


func _physics_process(delta: float) -> void:
	if paused:
		return

	_perform_shake(delta)

	process_free_camera_input(delta)
	process_tof_camera_input(delta)
	process_aw_camera_input(delta)

	if camera_in_transit or ai_operated or script_operated:
		return

	process_movement_input(delta)


func process_free_camera_input(delta: float) -> void:
	if camera_mode != MODE_FREE:
		return

	var axis_value: Vector2 = Vector2()

	axis_value.x = Input.get_joy_axis(device_id, CAMERA_AXIS_X)
	axis_value.y = Input.get_joy_axis(device_id, CAMERA_AXIS_Y)

	var zoom_value: Vector2 = Vector2()
	zoom_value.x = Input.get_joy_axis(device_id, CAMERA_AXIS_ZOOM_IN)
	zoom_value.y = Input.get_joy_axis(device_id, CAMERA_AXIS_ZOOM_OUT)

	if abs(axis_value.x) > DEADZONE:
		camera_angle_y -= rotate_speed * axis_value.x * delta

	if camera_angle_y > 360.0:
		camera_angle_y -= 360.0
	if camera_angle_y < 0.0:
		camera_angle_y += 360.0

	if abs(axis_value.y) > DEADZONE:
		camera_angle_x += rotate_speed * axis_value.y * delta
		camera_angle_x = clamp(camera_angle_x, camera_min_deg, camera_max_deg)

	if abs(zoom_value.x) > DEADZONE:
		zoom_value.y = 0.0
		camera_distance += zoom_speed * -zoom_value.x * delta
		camera_distance = clamp(camera_distance, camera_distance_min, camera_distance_max)

	if abs(zoom_value.y) > DEADZONE:
		camera_distance += zoom_speed * zoom_value.y * delta
		camera_distance = clamp(camera_distance, camera_distance_min, camera_distance_max)


func process_tof_camera_input(delta: float) -> void:
	if camera_mode != MODE_TOF:
		return

	var zoom_value: Vector2 = Vector2()
	zoom_value.x = Input.get_joy_axis(device_id, CAMERA_AXIS_ZOOM_IN)
	zoom_value.y = Input.get_joy_axis(device_id, CAMERA_AXIS_ZOOM_OUT)

	if abs(zoom_value.x) > DEADZONE:
		zoom_value.y = 0.0
		tof_camera_distance += zoom_speed * -zoom_value.x * delta
		tof_camera_distance = clamp(tof_camera_distance, tof_camera_distance_min, tof_camera_distance_max)

	if abs(zoom_value.y) > DEADZONE:
		tof_camera_distance += zoom_speed * zoom_value.y * delta
		tof_camera_distance = clamp(tof_camera_distance, tof_camera_distance_min, tof_camera_distance_max)


func process_aw_camera_input(delta: float) -> void:
	if camera_mode != MODE_AW:
		return

	var zoom_value: Vector2 = Vector2()
	zoom_value.x = Input.get_joy_axis(device_id, CAMERA_AXIS_ZOOM_IN)
	zoom_value.y = Input.get_joy_axis(device_id, CAMERA_AXIS_ZOOM_OUT)

	if abs(zoom_value.x) > DEADZONE:
		zoom_value.y = 0.0
		aw_camera_distance += zoom_speed * -zoom_value.x * delta
		aw_camera_distance = clamp(aw_camera_distance, aw_camera_distance_min, aw_camera_distance_max)

	if abs(zoom_value.y) > DEADZONE:
		aw_camera_distance += zoom_speed * zoom_value.y * delta
		aw_camera_distance = clamp(aw_camera_distance, aw_camera_distance_min, aw_camera_distance_max)


func process_movement_input(delta: float) -> void:
	var axis_value: Vector2 = Vector2()

	axis_value.x = -Input.get_joy_axis(device_id, MOVEMENT_AXIS_X)
	axis_value.y = -Input.get_joy_axis(device_id, MOVEMENT_AXIS_Y)

	if camera_pan.x != 0:
		axis_value.x = camera_pan.x
	if camera_pan.y != 0:
		axis_value.y = camera_pan.y

	if camera_mode == MODE_FREE:
		axis_value = axis_value.rotated(deg_to_rad(-camera_angle_y))
	if camera_mode == MODE_TOF:
		axis_value = axis_value.rotated(deg_to_rad(-45))
	if camera_mode == MODE_AW:
		axis_value = axis_value.rotated(deg_to_rad(0))

	if axis_value.length() > DEADZONE && not reset_stick:
		var cam_position: Vector3 = get_position()
		cam_position.x -= axis_value.x * move_speed * delta
		cam_position.z -= axis_value.y * move_speed * delta

		cam_position.x = clamp(cam_position.x, 0, camera_space_size)
		cam_position.z = clamp(cam_position.z, 0, camera_space_size)

		set_position(cam_position)
		snap_tile_box_to_camera = true
	elif axis_value.length() < DEADZONE && reset_stick:
		reset_stick = false


func switch_camera() -> void:
	if camera_mode == MODE_TOF:
		camera_mode = MODE_AW
		camera_aw.make_current()
		_set_near_blur(0)
		return
	if camera_mode == MODE_AW:
		camera_mode = MODE_FREE
		camera_lens.make_current()
		_set_near_blur(0)
		return
	if camera_mode == MODE_FREE:
		camera_mode = MODE_TOF
		camera_tof.make_current()
		_set_near_blur(tof_camera_distance)
		return


func switch_to_camera_style(style: String) -> void:
	if style == MODE_TOF:
		camera_mode = MODE_TOF
		camera_tof.make_current()
	if style == MODE_AW:
		camera_mode = MODE_AW
		camera_aw.make_current()
	if style == MODE_FREE:
		camera_mode = MODE_FREE
		camera_lens.make_current()


func force_stick_reset() -> void:
	reset_stick = true


func move_camera_to_position(destination: Vector2) -> void:
	var camera_position: Vector3 = get_position()

	camera_start = Vector2(camera_position.x, camera_position.z)
	camera_destination = destination
	camera_transit_time = 0.0
	camera_in_transit = true


func set_camera_position(cam_position: Vector2) -> void:
	var current_position: Vector3 = get_position()
	current_position.x = cam_position.x
	current_position.z = cam_position.y

	set_position(current_position)


func pan_camera(delta: float) -> void:
	camera_transit_time += delta * camera_auto_pan_speed_modifier

	var transit_time: float = camera_transit_time
	if transit_time > 1.0:
		transit_time = 1.0

	var interpolated_position: Vector2 = camera_start.lerp(camera_destination, transit_time)

	var camera_position: Vector3 = get_position()
	var camera_position_2d: Vector2 = Vector2(camera_position.x, camera_position.z)
	var smooth_position: Vector2 = camera_position_2d.lerp(interpolated_position, delta * camera_auto_pan_follow_speed)

	camera_position.x = smooth_position.x
	camera_position.z = smooth_position.y

	set_position(camera_position)

	if camera_zoom_fraction != -1.0:
		camera_distance = camera_zoom_start + (camera_distance_min + (camera_distance_max - camera_distance_min) * camera_zoom_fraction - camera_zoom_start) * transit_time
		tof_camera_distance = camera_tof_zoom_start + (tof_camera_distance_min + (tof_camera_distance_max - tof_camera_distance_min) * camera_zoom_fraction - camera_tof_zoom_start) * transit_time
		aw_camera_distance = camera_aw_zoom_start + (aw_camera_distance_min + (aw_camera_distance_max - aw_camera_distance_min) * camera_zoom_fraction - camera_aw_zoom_start) * transit_time

	if camera_transit_time >= 1.4:
		camera_start = Vector2(-1, -1)
		camera_destination = Vector2(-1, -1)
		camera_transit_time = 0.0
		camera_in_transit = false
		camera_zoom_start = -1
		camera_tof_zoom_start = -1
		camera_aw_zoom_start = -1
		camera_zoom_fraction = -1


func set_camera_zoom(fraction: float) -> void:
	camera_zoom_start = _camera_distance
	camera_tof_zoom_start = _tof_camera_distance
	camera_aw_zoom_start = _aw_camera_distance
	camera_zoom_fraction = fraction


func shake() -> void:
	shakes_left = 3
	last_shake_time = 900.0


func _perform_shake(delta: float) -> void:
	var shake_offset: Vector2 = Vector2(0, 0)
	last_shake_time += delta

	if last_shake_time > 0.04:
		last_shake_time = 0.0
		if shakes_left > 0:
			shakes_left -= 1
			shake_offset.x = SHAKE_MAX_MAGNITUDE * randf_range(-1, 1)
			shake_offset.y = SHAKE_MAX_MAGNITUDE * randf_range(-1, 1)

		_set_camera_translation(camera_lens, shake_offset)
		_set_camera_translation(camera_tof, shake_offset)
		_set_camera_translation(camera_aw, shake_offset)


func _set_camera_translation(camera: Camera3D, offset: Vector2) -> void:
	var camera_position: Vector3 = camera.get_position()
	camera_position.x = offset.x
	camera_position.y = offset.y
	camera.set_position(camera_position)


func _shift_camera_translation(offset: Vector2) -> void:
	var current_position: Vector3 = get_position()
	current_position.x += offset.x
	current_position.z += offset.y

	current_position.x = clamp(current_position.x, 0, camera_space_size)
	current_position.z = clamp(current_position.z, 0, camera_space_size)

	set_position(current_position)


func _mouse_zoom_in() -> void:
	_mouse_zoom(-mouse_zoom_step)


func _mouse_zoom_out() -> void:
	_mouse_zoom(mouse_zoom_step)


func _mouse_zoom(step: float) -> void:
	camera_distance += step
	camera_distance = clamp(camera_distance, camera_distance_min, camera_distance_max)

	tof_camera_distance += step
	tof_camera_distance = clamp(tof_camera_distance, tof_camera_distance_min, tof_camera_distance_max)

	aw_camera_distance += step
	aw_camera_distance = clamp(aw_camera_distance, aw_camera_distance_min, aw_camera_distance_max)


func _mouse_shift_camera(relative_offset: Vector2) -> void:
	var camera_fraction: float
	if camera_mode == MODE_TOF:
		camera_fraction = float(tof_camera_distance) / float(tof_camera_distance_max)
		relative_offset = relative_offset * camera_fraction * Vector2(0.11, 0.22)
		relative_offset = relative_offset.rotated(deg_to_rad(-45))
	if camera_mode == MODE_AW:
		camera_fraction = float(aw_camera_distance) / float(aw_camera_distance_max)
		relative_offset = relative_offset * camera_fraction * Vector2(0.11, 0.155)
	if camera_mode == MODE_FREE:
		camera_fraction = float(camera_distance) / float(camera_distance_max)
		relative_offset = relative_offset * camera_fraction * 0.06
		relative_offset = relative_offset.rotated(deg_to_rad(-camera_angle_y))

	_shift_camera_translation(-relative_offset)


func get_zoom_fraction() -> float:
	return (camera_distance - camera_distance_min) / (camera_distance_max - camera_distance_min)


func get_position_state() -> Array[float]:
	var camera_position: Vector3 = get_position()

	return [camera_position.x, camera_position.y, camera_position.z, camera_distance, tof_camera_distance, aw_camera_distance]


func restore_from_state(state: Array[float]) -> void:
	set_position(Vector3(state[0], state[1], state[2]))
	if state.size() > 3:
		camera_distance = state[3]
		tof_camera_distance = state[4]
		aw_camera_distance = state[5]


func _on_edge_pan(direction_vector: Array) -> void:
	if mouse_drag:
		camera_pan.x = 0
		camera_pan.y = 0
		return

	if not settings.get_option("edge_pan"):
		return

	if direction_vector[0] != null:
		camera_pan.x = direction_vector[0]
	if direction_vector[1] != null:
		camera_pan.y = direction_vector[1]


func _set_near_blur(magnitude: float) -> void:
	_last_used_blur_magnitude = magnitude
	if not settings.get_option("tilt_shift_enabled"):
		camera_tof.attributes.dof_blur_near_enabled = false
		return

	var near_threshold: float = 0.60
	if magnitude > 0:
		var camera_fraction: float = float(magnitude - tof_camera_distance_min) / float(tof_camera_distance_max - tof_camera_distance_min)

		if camera_fraction > near_threshold:
			camera_tof.attributes.dof_blur_near_enabled = true
			camera_tof.attributes.dof_blur_near_distance = 90 * ((camera_fraction - near_threshold) / (1.0 - near_threshold))
		else:
			camera_tof.attributes.dof_blur_near_enabled = false
	else:
		camera_tof.attributes.dof_blur_near_enabled = false


func _settings_changed(key: String, new_value: Variant) -> void:
	if key == "tilt_shift_enabled":
		camera_tof.attributes.dof_blur_far_enabled = new_value
		_set_near_blur(_last_used_blur_magnitude)
