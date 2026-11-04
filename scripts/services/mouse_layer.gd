class_name MouseLayerClass
extends Node


var initialized: bool = false
var mouse_layer: Node3D = Node3D.new()
var ground_points: Dictionary[String, GroundTile] = {}
var dummy_ground_template: PackedScene = preload("res://scenes/tiles/ground/base_ground.tscn")


func initialize(size: int, tile_size: int) -> void:
	if initialized:
		return

	initialized = true
	var key: String
	for x: int in range(size):
		for y: int in range(size):
			key = str(x) + "_" + str(y)
			ground_points[key] = dummy_ground_template.instantiate()
			mouse_layer.add_child(ground_points[key])
			ground_points[key].prepare()
			ground_points[key].mouse_collision.connect("mouse_entered", Callable(ground_points[key].mouse_collision, "_on_mouse_collision_mouse_entered"))
			ground_points[key].set_position(Vector3(x * tile_size, 0, y * tile_size))


func detach() -> void:
	var parent: Node = mouse_layer.get_parent()
	if parent != null:
		parent.remove_child(mouse_layer)


func destroy() -> void:
	mouse_layer.free()
