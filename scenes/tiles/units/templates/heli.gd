class_name HeliUnit
extends BaseUnit


var passenger: BaseUnit = null


func disable_shadow() -> void:
	super.disable_shadow()

	for child: Node in $"mesh_anchor/mesh/rotor".get_children():
		if child is MeshInstance3D:
			child.cast_shadow = 0
		if child is Node3D:
			for subchild: Node in child.get_children():
				if subchild is MeshInstance3D:
					subchild.cast_shadow = 0


func get_dict() -> Dictionary[String, Variant]:
	var new_dict: Dictionary[String, Variant] = super.get_dict()

	if self.passenger != null:
		new_dict["passenger"] = self.passenger.get_dict()

	return new_dict
