class_name IconsFactory

var disk: PackedScene = preload("res://scenes/ui/icons/disk.tscn")
var quicksave: PackedScene = preload("res://scenes/ui/icons/quicksave.tscn")
var back: PackedScene = preload("res://scenes/ui/icons/back.tscn")
var quit: PackedScene = preload("res://scenes/ui/icons/quit.tscn")
var trash: PackedScene = preload("res://scenes/ui/icons/trash.tscn")
var tick: PackedScene = preload("res://scenes/ui/icons/tick.tscn")
var star: PackedScene = preload("res://scenes/ui/icons/star.tscn")
var star2: PackedScene = preload("res://scenes/ui/icons/star2.tscn")
var info: PackedScene = preload("res://scenes/ui/icons/info.tscn")
var book: PackedScene = preload("res://scenes/ui/icons/book.tscn")
var cross: PackedScene = preload("res://scenes/ui/icons/cross.tscn")
var arrow_left: PackedScene = preload("res://scenes/ui/icons/arrow_left.tscn")
var arrow_right: PackedScene = preload("res://scenes/ui/icons/arrow_right.tscn")
var cog: PackedScene = preload("res://scenes/ui/icons/cog.tscn")
var hourglass: PackedScene = preload("res://scenes/ui/icons/hourglass.tscn")
var coin: PackedScene = preload("res://scenes/ui/icons/coin.tscn")
var pen: PackedScene = preload("res://scenes/ui/icons/pen.tscn")

var tof: PackedScene = preload("res://scenes/ui/icons/tof.tscn")

var deep_strike: PackedScene = preload("res://scenes/ui/icons/abilities/deep_strike.tscn")
var infiltration: PackedScene = preload("res://scenes/ui/icons/abilities/infiltration.tscn")
var targeting_automaton: PackedScene = preload("res://scenes/ui/icons/abilities/targeting_automaton.tscn")
var hardened_armour: PackedScene = preload("res://scenes/ui/icons/abilities/hardened_armour.tscn")
var precision_strike: PackedScene = preload("res://scenes/ui/icons/abilities/precision_strike.tscn")
var supply: PackedScene = preload("res://scenes/ui/icons/abilities/supply.tscn")
var inspire: PackedScene = preload("res://scenes/ui/icons/abilities/inspire.tscn")
var promote: PackedScene = preload("res://scenes/ui/icons/abilities/promote.tscn")

var heavy_weapon: PackedScene = preload("res://scenes/ui/icons/abilities/heavy_weapon.tscn")
var long_range_shell: PackedScene = preload("res://scenes/ui/icons/abilities/long_range_shell.tscn")
var pick_up: PackedScene = preload("res://scenes/ui/icons/abilities/pick_up.tscn")
var drop_off: PackedScene = preload("res://scenes/ui/icons/abilities/drop_off.tscn")
var medkit: PackedScene = preload("res://scenes/ui/icons/abilities/medkit.tscn")
var repair_kit: PackedScene = preload("res://scenes/ui/icons/abilities/repair_kit.tscn")
var missile: PackedScene = preload("res://scenes/ui/icons/abilities/missile.tscn")
var heavy_missile: PackedScene = preload("res://scenes/ui/icons/abilities/heavy_missile.tscn")
var rapid_response: PackedScene = preload("res://scenes/ui/icons/abilities/rapid_response.tscn")

var blue_gem: PackedScene = preload("res://scenes/ui/icons/nations/blue.tscn")
var red_gem: PackedScene = preload("res://scenes/ui/icons/nations/red.tscn")
var green_gem: PackedScene = preload("res://scenes/ui/icons/nations/green.tscn")
var yellow_gem: PackedScene = preload("res://scenes/ui/icons/nations/yellow.tscn")
var black_gem: PackedScene = preload("res://scenes/ui/icons/nations/black.tscn")

var named_icons: Dictionary[String, PackedScene] = {
	"disk" : disk,
	"quicksave" : quicksave,
	"back" : back,
	"quit" : quit,
	"trash" : trash,
	"tick" : tick,
	"star" : star,
	"star2" : star2,
	"info" : info,
	"book" : book,
	"cross" : cross,
	"arrow_left" : arrow_left,
	"arrow_right" : arrow_right,
	"cog" : cog,
	"hourglass" : hourglass,
	"coin" : coin,
	"pen" : pen,

	"tof" : tof,

	"deep_strike" : deep_strike,
	"infiltration" : infiltration,
	"targeting_automaton" : targeting_automaton,
	"hardened_armour" : hardened_armour,
	"precision_strike" : precision_strike,
	"supply" : supply,
	"inspire" : inspire,
	"promote" : promote,

	"heavy_weapon" : heavy_weapon,
	"long_range_shell" : long_range_shell,
	"pick_up" : pick_up,
	"drop_off" : drop_off,
	"medkit" : medkit,
	"repair_kit" : repair_kit,
	"missile" : missile,
	"heavy_missile" : heavy_missile,
	"rapid_response" : rapid_response,

	"blue_gem" : blue_gem,
	"red_gem" : red_gem,
	"green_gem" : green_gem,
	"yellow_gem" : yellow_gem,
	"black_gem" : black_gem,
}


func get_named_icon(name: String) -> Node2D:
	if named_icons.has(name):
		return named_icons[name].instantiate()
	return null
