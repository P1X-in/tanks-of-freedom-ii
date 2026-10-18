class_name BaseUILogicEventObserver

var board: GameBoard = null
var suspended: int = false
var observed_event_type: Array[String] = []


func _init(_board: GameBoard) -> void:
	board = _board


func observe(event: BaseAILogicEvent) -> void:
	if suspended:
		return

	_observe(event)

func _observe(_event: BaseAILogicEvent) -> void:
	return


func activate() -> void:
	suspended = false


func deactivate() -> void:
	suspended = true
