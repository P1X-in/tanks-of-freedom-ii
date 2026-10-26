class_name TileBox
extends Node3D


@onready var mesh: MeshInstance3D = $"mesh"


func set_mesh_material(material: Material) -> void:
	mesh.set_surface_override_material(0, material)
