class_name UnlockHudOutcome
extends BaseStoryOutcome


func _init() -> void:
	delay = 0.3

func _execute(_metadata: Dictionary[String, Variant]) -> void:
	if not board.state.is_current_player_ai():
		board.ui.hide_cinematic_bars()
		board.map.camera.ai_operated = false
		board.map.show_tile_box()
