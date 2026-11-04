class_name ObserversManager


var board: GameBoard
var basic_observers: Array[Resource] = [
	preload("res://scenes/board/logic/observers/experience.gd"),
	preload("res://scenes/board/logic/observers/hero_spawn.gd"),
]


func _init(_board: GameBoard) -> void:
	board = _board
	_register_basic_observers()


func _register_basic_observers() -> void:
	var observer: BaseAILogicEventObserver

	for template: Resource in basic_observers:
		observer = template.new(board)

		for event_type: String in observer.observed_event_type:
			board.events.register_observer(event_type, observer, 'observe')
