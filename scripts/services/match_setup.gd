class_name MatchSetupData
extends Node


var setup: Array[Dictionary] = []
var stored_setup: Array[Dictionary] = []
var map_name: String

var campaign_name: String = ""
var mission_no: int = 0

var campaign_win: bool = false
var has_won: bool = false
var animate_medal: bool = false

var restore_save_id: String = ""
var is_multiplayer: bool = false

var turn_limit: int = 0
var time_limit: int = 0


func reset() -> void:
	setup = []
	map_name = ""
	campaign_name = ""
	mission_no = 0
	campaign_win = false
	has_won = false
	animate_medal = false
	restore_save_id = ""
	is_multiplayer = false
	turn_limit = 0
	time_limit = 0


func store_setup() -> void:
	stored_setup = setup


func restore_setup() -> void:
	setup = stored_setup


func add_player(side: String, ap: int, type: String, alive: bool = true, team: int = -1, peer_id: int = -1) -> void:
	setup.append({
		"side" : side,
		"ap" : ap,
		"type": type,
		"alive": alive,
		"team": team,
		"peer_id": peer_id
	})
