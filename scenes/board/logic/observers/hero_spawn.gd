class_name HeroSpawnAILogicEventObserver
extends BaseAILogicEventObserver


func _init(_board: GameBoard) -> void:
	super(_board)
	observed_event_type = ['unit_spawned']


func _observe(event: BaseAILogicEvent) -> void:
	if event.unit.unit_class != "hero":
		return

	board.state.auto_set_hero(event.unit)
