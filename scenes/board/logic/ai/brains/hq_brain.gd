class_name HQBrain
extends AbstractAIBuildingBrain


func _calculate_value(ability: ProductionAbility, bonus: int, units_stats: Dictionary[String, int], ap: int) -> int:
	var value: int = super._calculate_value(ability, bonus, units_stats, ap)

	value -= 20

	return value
