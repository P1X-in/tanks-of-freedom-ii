class_name BrainsTemplates


var brains: Dictionary[String, AbstractAIBrain] = {
	"hq" : HQBrain.new(),
	"barracks" : BarracksBrain.new(),
	"factory" : FactoryBrain.new(),
	"airfield" : AirfieldBrain.new(),

	"infantry" : InfantryBrain.new(),
	"tank" : TankBrain.new(),
	"heli" : HeliBrain.new(),
	"mobile_infantry" : MobileInfantryBrain.new(),
	"rocket_artillery" : RocketArtilleryBrain.new(),
	"scout" : ScoutBrain.new(),

	"hero_admiral" : AdmiralBrain.new(),
	"hero_captain" : CaptainBrain.new(),
	"hero_commando" : CommandoBrain.new(),
	"hero_general" : GeneralBrain.new(),
	"hero_gentleman" : GentlemanBrain.new(),
	"hero_noble" : NobleBrain.new(),
	"hero_prince" : PrinceBrain.new(),
	"hero_warlord" : WarlordBrain.new(),

	"npc" : NpcBrain.new(),
	"hero" : HeroBrain.new()
}

var assigned_brains: Dictionary[String, AbstractAIBrain] = {
	"modern_airfield" : brains['airfield'],
	"modern_barracks" : brains['barracks'],
	"modern_factory" : brains['factory'],
	"modern_hq" : brains['hq'],
	"steampunk_airfield" : brains['airfield'],
	"steampunk_barracks" : brains['barracks'],
	"steampunk_factory" : brains['factory'],
	"steampunk_hq" : brains['hq'],
	"futuristic_airfield" : brains['airfield'],
	"futuristic_barracks" : brains['barracks'],
	"futuristic_factory" : brains['factory'],
	"futuristic_hq" : brains['hq'],
	"feudal_airfield" : brains['airfield'],
	"feudal_barracks" : brains['barracks'],
	"feudal_factory" : brains['factory'],
	"feudal_hq" : brains['hq'],
}


func get_brain_for_template(template_name: String) -> AbstractAIBrain:
	if assigned_brains.has(template_name):
		return assigned_brains[template_name]

	return null


func get_brain_for_unit(unit: BaseUnit) -> AbstractAIBrain:
	if unit.unit_class == "hero":
		if brains.has(unit.template_name):
			return brains[unit.template_name]

	if brains.has(unit.unit_class):
		return brains[unit.unit_class]

	return null
