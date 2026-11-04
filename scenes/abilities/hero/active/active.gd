class_name ActiveHeroUnitAbility
extends HeroUnitAbility

@export var named_icon: String = ""
@export var marker_colour: String = "green"

func _init() -> void:
	TYPE = "hero_active"


func execute(board: GameBoard, position: Vector2i) -> void:
	super.execute(board, position)
	board.use_current_player_ap(ap_cost)
	source.use_move(1)


func is_tile_applicable(_tile: AbstractMapTile, _source_tile: AbstractMapTile) -> bool:
	return true
