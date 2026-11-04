class_name ActiveUnitAbility
extends UnitAbility

@export var named_icon: String = ""
@export var marker_colour: String = "green"

func _init() -> void:
	TYPE = "active"


func execute(board: GameBoard, position: Vector2i) -> void:
	board.use_current_player_ap(get_cost())
	super.execute(board, position)
	source.use_move(1)

	if not board.state.is_current_player_ai():
		board.active_ability = null
		position = board.selected_tile.position
		board.unselect_tile()
		board.select_tile(position)


func is_tile_applicable(_tile: AbstractMapTile, _source_tile: AbstractMapTile) -> bool:
	return true
