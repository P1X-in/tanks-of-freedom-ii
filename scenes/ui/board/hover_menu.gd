class_name HoverMenu
extends Control


const FADE_OUT_TIME: float = 3.0


@onready var animations: AnimationPlayer = $"animations"

var board: GameBoard = null
var fade_out_timer: float = 0.0
var hover_stack: int = 0

var hovered_button: String = ""


func _ready() -> void:
	pass


func _input(event: InputEvent) -> void:
	if not get_window().has_focus():
		return

	if board == null:
		return

	if event is InputEventMouseMotion:
		fade_out_timer = 0.0
		if _should_pop_up():
			_fade_in()

	if is_visible():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			call_deferred("_perform_action")


func _should_pop_up() -> bool:
	return not is_visible() and board._can_current_player_perform_actions() and not board.ui.radial.is_visible() and not board.ui.is_popup_open()


func _should_clear() -> bool:
	return is_visible() and (not board._can_current_player_perform_actions() or board.ui.radial.is_visible() or board.ui.is_popup_open())


func _physics_process(delta: float) -> void:
	if board == null:
		return

	if board.selected_tile != null:
		if board.selected_tile.building.is_present():
			$"build_button".show()
		else:
			$"build_button".hide()

		if board.selected_tile.unit.is_present():
			$"stats_button".show()
			if board.selected_tile.unit.tile.has_active_ability():
				$"skills_button".show()
			else:
				$"skills_button".hide()
		else:
			$"stats_button".hide()
			$"skills_button".hide()
	else:
		$"build_button".hide()
		$"stats_button".hide()
		$"skills_button".hide()


	if is_visible() and fade_out_timer > FADE_OUT_TIME:
		_fade_out()

	if _should_clear():
		_fade_out()

	fade_out_timer += delta


func _fade_in() -> void:
	hover_stack = 0
	animations.play("show")


func _fade_out() -> void:
	hover_stack = 0
	animations.play("hide")


func _on_mouse_click_mouse_entered(button: String) -> void:
	if board == null:
		return

	hover_stack += 1
	hovered_button = button

	if button == "turn":
		$"turn_button/white".show()
	elif button == "build":
		$"build_button/button_anchor/white".show()
	elif button == "stats":
		$"stats_button/button_anchor/white".show()
	elif button == "skills":
		$"skills_button/button_anchor/white".show()


func _on_mouse_click_mouse_exited(button: String) -> void:
	if board == null:
		return

	hover_stack -= 1
	if hovered_button == button:
		hovered_button = ""

	if button == "turn":
		$"turn_button/white".hide()
	elif button == "build":
		$"build_button/button_anchor/white".hide()
	elif button == "stats":
		$"stats_button/button_anchor/white".hide()
	elif button == "skills":
		$"skills_button/button_anchor/white".hide()


func _perform_action() -> void:
	if board == null:
		return

	if hovered_button == "turn":
		board.check_end_turn()
		_fade_out()
	elif hovered_button == "build":
		board._show_contextual_select_radial(true)
	elif hovered_button == "stats":
		board._open_context_panel_for_active_tile()
	elif hovered_button == "skills":
		board._show_contextual_select_radial(true)

	hovered_button = ""
