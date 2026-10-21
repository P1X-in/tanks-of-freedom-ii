class_name HeroAbilityOutcome
extends BaseStoryOutcome


var side: String
var suspended: bool


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var heroes: Array[HeroUnit] = board.state.get_heroes_for_side(side)

	for hero: HeroUnit in heroes:
		if suspended:
			hero.disable_abilities()
		else:
			hero.enable_abilities()


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	side = details['side']
	suspended = details['suspended']
