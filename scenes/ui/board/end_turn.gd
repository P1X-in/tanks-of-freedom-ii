class_name EndTurnView
extends Node2D


@onready var progress: ProgressBar = $"background/progress"


func reset() -> void:
	progress.value = 0

func set_progress(value: float) -> void:
	progress.value = value
