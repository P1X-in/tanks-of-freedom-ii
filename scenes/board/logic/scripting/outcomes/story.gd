class_name StoryOutcome
extends BaseStoryOutcome


var steps: Array[BaseStoryOutcome] = []


func _execute(metadata: Dictionary[String, Variant]) -> void:
	board.map.camera.script_operated = true
	for step: BaseStoryOutcome in steps:
		while board.ui.is_panel_open():
			await board.get_tree().create_timer(0.1).timeout
		step.execute(metadata)

		if step.delay > 0:
			await board.get_tree().create_timer(step.delay).timeout

	board.map.camera.script_operated = false


func add_step(step: BaseStoryOutcome) -> void:
	steps.append(step)
