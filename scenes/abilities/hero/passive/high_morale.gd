class_name HighMoraleAbility
extends PassiveHeroAbility


const INFANTRY_TEMPLATES: Array[String] = [
	"blue_infantry",
	"blue_m_inf",
	"red_infantry",
	"red_m_inf",
	"green_infantry",
	"green_m_inf",
	"yellow_infantry",
	"yellow_m_inf",
]


func get_passive_modifiers(template_name: String) -> Dictionary[String, int]:
	if template_name in INFANTRY_TEMPLATES:
		return {
			"attack" : 1,
			"armor" : 1,
		}

	return {}
