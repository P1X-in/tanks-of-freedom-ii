class_name LockHudOutcome
extends BaseStoryOutcome


func _init() -> void:
	delay = 0.3

func _execute(_metadata: Dictionary[String, Variant]) -> void:
	if not board.state.is_current_player_ai():
		board.ui.show_cinematic_bars()
		board.map.camera.ai_operated = true
		board.map.hide_tile_box()
		board.call_deferred("unselect_tile")
