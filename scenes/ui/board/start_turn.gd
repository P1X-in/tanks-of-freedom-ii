class_name StartTurnView
extends Node2D


@onready var animations: AnimationPlayer = $"animations"

@onready var blue_player: Label = $"background/blue_player"
@onready var red_player: Label = $"background/red_player"
@onready var yellow_player: Label = $"background/yellow_player"
@onready var green_player: Label = $"background/green_player"
@onready var black_player: Label = $"background/black_player"

@onready var turn_label: Label = $"background/turn"


func flash(player: String, turn: int) -> void:
	_reset_labels()
	turn_label.set_text(tr("TR_TURN") + " " + str(turn))

	match player:
		"blue":
			blue_player.show()
		"red":
			red_player.show()
		"yellow":
			yellow_player.show()
		"green":
			green_player.show()
		"black":
			black_player.show()

	animations.play("show")


func _reset_labels() -> void:
	blue_player.hide()
	red_player.hide()
	yellow_player.hide()
	green_player.hide()
	black_player.hide()
