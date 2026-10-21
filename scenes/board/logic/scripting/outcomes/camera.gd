class_name CameraOutcome
extends BaseStoryOutcome


var where: Vector2i
var zoom: float = -1.0


func _init() -> void:
	delay = 1


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	board.map.move_camera_to_position_if_far_away(where, 0, zoom)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	where = Vector2i(details['where'][0], details['where'][1])
	if details.has('zoom'):
		zoom = details['zoom']
