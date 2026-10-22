class_name AIManager


var board: GameBoard
var collector: AIActionsCollector

var _ai_paused: bool = false
var _ai_abort: bool = false

const FAILSAFE: int = 4
var _failsafe_counter: int = 0
var _last_action_signature: String = ""

var _reserved_ap: int = 0


func _init(board_object: GameBoard) -> void:
	board = board_object
	collector = AIActionsCollector.new(board_object)


func run() -> void:
	_failsafe_counter = 0
	_reserved_ap = 0
	call_deferred("_ai_tick")


func reserve_ap(amount: int) -> void:
	_reserved_ap += amount


func _finish_run() -> void:
	board.end_turn()


func _ai_tick() -> void:
	if _ai_abort:
		return

	while _ai_paused or board.map.camera.camera_in_transit or board.map.camera.script_operated:
		var timer: SceneTreeTimer = board.get_tree().create_timer(0.1)
		timer.connect("timeout", Callable(self, "_ai_tick"))
		return

	if _ai_abort:
		return

	var selected_action: AbstractAIAction = await collector.select_best_action()

	await board.get_tree().create_timer(0.1).timeout

	if selected_action != null and _failsafe_counter < FAILSAFE:
		if selected_action.target != null and board.map.move_camera_to_position_if_far_away(selected_action.target.position):
			await board.get_tree().create_timer(1).timeout
			if _ai_abort:
				return
			if _ai_paused:
				call_deferred("_ai_tick")
				return

		if _failsafe_counter > 0:
			board.map.camera.camera_in_transit = false
		@warning_ignore("redundant_await")
		await selected_action.perform(board)

		if str(selected_action) == _last_action_signature:
			_failsafe_counter += 1
		else:
			_failsafe_counter = 0
		_last_action_signature = str(selected_action)

		call_deferred("_ai_tick")
	else:
		if _failsafe_counter >= FAILSAFE:
			print("AI failsafe")
			print(selected_action)

		if not _ai_abort:
			call_deferred("_finish_run")


func abort() -> void:
	_ai_abort = true
