class_name ExperienceAILogicObserver
extends BaseAILogicEventObserver


func _init(_board: GameBoard) -> void:
	super(_board)
	observed_event_type = ['unit_destroyed']


func _observe(event: BaseAILogicEvent) -> void:
	if event.attacker != null:
		event.attacker.score_kill()
