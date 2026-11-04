class_name FlyableGameMapTile
extends GameMapTile


func hide_mesh() -> void:
	super.hide_mesh()
	#$"flyable_tile".hide()
