class_name MultiplayerUi
extends Control

@onready var announcement_label: Label = $"announcement"


func set_announcement(announcement: String) -> void:
	announcement_label.set_text(announcement)
	announcement_label.show()


func clear_announcement() -> void:
	announcement_label.hide()
