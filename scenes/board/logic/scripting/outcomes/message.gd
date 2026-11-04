class_name MessageOutcome
extends BaseStoryOutcome


var text: String
var portrait: String = ""
var name: String
var side: String = "left"
var colour: String = ""
var font_size: int = 16
var sound: String = ""


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var actor: Dictionary[String, Variant] = {
		'portrait' : portrait,
		'portrait_tile' : board.map.templates.get_template(portrait),
		'name' : name,
		'side' : side
	}

	actor['portrait_tile'].tile_view_height_cam_modifier = -0.2

	if colour != null and colour != "":
		var material_type: String = board.map.templates.MATERIAL_NORMAL
		if actor['portrait_tile'].uses_metallic_material:
			material_type = board.map.templates.MATERIAL_METALLIC

		actor['portrait_tile'].set_side_materials(board.map.templates.get_side_material(colour, material_type), board.map.templates.get_side_material(colour, material_type))

	board.ui.show_story_dialog(text, actor, font_size)

	if sound != null and sound != "":
		board.audio.play(sound)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	name = details['name']
	if details.has("portrait"):
		portrait = details['portrait']
	if details.has("side"):
		side = details['side']
	if details.has("colour"):
		colour = details['colour']
	if details.has("font_size"):
		font_size = details['font_size']
	if details.has("sound"):
		sound = details['sound']
	text = details['text']
