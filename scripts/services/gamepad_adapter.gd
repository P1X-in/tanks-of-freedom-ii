class_name GamepadAdapterClass
extends Node

const DEADZONE: float = 0.5
const MOVEMENT_AXIS_X: JoyAxis = JOY_AXIS_LEFT_X
const MOVEMENT_AXIS_Y: JoyAxis = JOY_AXIS_LEFT_Y

const UI_UP: String = "ui_up"
const UI_DOWN: String = "ui_down"
const UI_LEFT: String = "ui_left"
const UI_RIGHT: String = "ui_right"

const BUTTON_INITIAL_INTERVAL: int = 500
const BUTTON_INTERVAL: int = 300


var state: Dictionary[String, Dictionary] = {}
var device_id: int = 0


var enabled: bool = false
var ticks: int = 0


func _ready() -> void:
	disable()


func enable() -> void:
	enabled = true
	set_physics_process(true)


func disable() -> void:
	set_physics_process(false)
	enabled = false
	reset()


func reset() -> void:
	var directions: Array[String] = [UI_UP, UI_DOWN, UI_LEFT, UI_RIGHT]

	for direction: String in directions:
		state[direction] = {
			"pressed" : false,
			"delay" : 0
		}


func _physics_process(delta: float) -> void:
	if not get_window().has_focus():
		return

	if not enabled:
		return

	increment_directions(delta)
	var axis_value: Vector2 = Vector2()

	axis_value.x = Input.get_joy_axis(device_id, MOVEMENT_AXIS_X)
	axis_value.y = Input.get_joy_axis(device_id, MOVEMENT_AXIS_Y)

	if abs(axis_value.x) > DEADZONE:
		if axis_value.x > 0:
			handle_direction(UI_RIGHT)
		else:
			handle_direction(UI_LEFT)
	elif abs(axis_value.y) > DEADZONE:
		if axis_value.y > 0:
			handle_direction(UI_DOWN)
		else:
			handle_direction(UI_UP)
	else:
		increment_directions(BUTTON_INTERVAL)
		ticks = 0


func increment_directions(delta: float) -> void:
	for direction: String in state.keys():
		state[direction]["delay"] += delta * 1000

func handle_direction(direction: String) -> void:
	if state[direction]["pressed"]:
		state[direction]["pressed"] = false

		emit_event(direction, false)
		return

	var step_delay: int = BUTTON_INTERVAL
	if ticks > 1:
		@warning_ignore("integer_division")
		step_delay = step_delay / 2
	if state[direction]["delay"] > step_delay:
		state[direction]["pressed"] = true
		state[direction]["delay"] = 0

		emit_event(direction, true)
		ticks += 1


func emit_event(direction: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(direction)
	else:
		Input.action_release(direction)

	var ev: InputEventAction = InputEventAction.new()
	ev.set_action(direction)
	ev.set_pressed(pressed)
	Input.parse_input_event(ev)
