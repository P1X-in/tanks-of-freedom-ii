class_name ReserveAPAction
extends AbstractAIAction


var amount: int = 0


func _init(ap_amount: int) -> void:
	amount = ap_amount


func perform(board: GameBoard) -> void:
	board.ai.reserve_ap(amount)


func _to_string() -> String:
	return "Reserved AP for next turn: " + str(amount)
