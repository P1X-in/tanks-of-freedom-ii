class_name MouseCollisionBox
extends Area3D

var tile_position: Vector2 = Vector2(0, 0)
var map: GameMap = null

func _on_mouse_collision_mouse_entered() -> void:
	if map != null:
		map.set_mouse_box_position(tile_position)
