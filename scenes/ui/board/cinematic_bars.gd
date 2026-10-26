class_name CinematicBars
extends Control


@onready var animations: AnimationPlayer = $"animations"

var is_extended: bool = false


func show_bars() -> void:
	animations.play("show")
	is_extended = true


func hide_bars() -> void:
	animations.play("hide")
	is_extended = false
