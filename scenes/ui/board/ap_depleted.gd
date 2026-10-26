class_name APDepleted
extends Node2D


@onready var animations: AnimationPlayer = $"animations"


func flash() -> void:
	animations.play("flash")
