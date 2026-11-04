class_name ObjectivesView
extends Control


@onready var wrapper: Control = $"objective_wrapper"
@onready var animations: AnimationPlayer = $"animations"
@onready var background: NinePatchRect = $"objective_wrapper/background"


@onready var objectives: Array[Label] = [
	$"objective_wrapper/obj1",
	$"objective_wrapper/obj2",
	$"objective_wrapper/obj3",
	$"objective_wrapper/obj4"
]
var raw_text: Array[String] = ["", "", "", ""]


func clear() -> void:
	for slot: Label in objectives:
		_clear_slot(slot)


func set_objective_slot(slot: int, text: String) -> void:
	raw_text[slot] = text
	objectives[slot].set_text(text)
	objectives[slot].show()


func clear_objective_slot(slot: int) -> void:
	_clear_slot(objectives[slot])


func _clear_slot(slot: Label) -> void:
	slot.set_text("")
	slot.hide()


func restore_from_state(state: Array[String]) -> void:
	for i: int in range(objectives.size()):
		if state[i] != null and state[i] != "":
			set_objective_slot(i, state[i])


func flash() -> void:
	if not animations.is_playing():
		animations.play("flash")


func fade_in() -> void:
	if not background.is_visible():
		animations.play("show")


func fade_out() -> void:
	if background.is_visible():
		animations.play("hide")
