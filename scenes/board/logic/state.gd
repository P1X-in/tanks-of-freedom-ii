class_name GameState


const PLAYER_HUMAN: String = "human"
const PLAYER_AI: String = "ai"


var current_player: int = 0
var turn: int = 1
var has_player_moved: bool = false

var players: Array[Dictionary] = []


func add_player(type: String, side: String, alive: bool = true, team: int = -1, peer_id: int = 0) -> void:
	players.append({
		"type": type,
		"side": side,
		"team": team,
		"ap" : 0,
		"alive" : alive,
		"heroes" : {},
		"peer_id" : peer_id
	})


func switch_to_next_player() -> void:
	current_player += 1
	has_player_moved = false
	if current_player >= players.size():
		current_player = 0
		turn += 1

	if not is_current_player_alive():
		switch_to_next_player()


func get_current_player() -> Dictionary[String, Variant]:
	return Dict.map_variant(players[current_player])


func get_current_ap() -> int:
	return int(get_current_param("ap"))


func get_current_side() -> String:
	return get_current_param("side")


func get_current_team() -> int:
	return get_player_team(get_current_param("side"))


func get_current_heroes() -> Dictionary[String, HeroUnit]:
	return get_current_param("heroes")


func get_player_id_by_side(side: String) -> int:
	var index: int = 0

	while index < players.size():
		if players[index]['side'] == side:
			return index
		index += 1

	return -1


func get_player_side_by_id(id: int) -> String:
	return players[id]['side']


func get_player_team_by_id(id: int) -> int:
	if id < 0:
		return id
	if players[id]['team'] != null and players[id]['team'] != -1:
		return players[id]['team']

	return id


func set_player_team(side: String, team: int) -> void:
	players[get_player_id_by_side(side)]["team"] = team


func get_player_team(side: String) -> int:
	return get_player_team_by_id(get_player_id_by_side(side))


func get_current_param(param_name: String) -> Variant:
	var player_data: Dictionary[String, Variant] = get_current_player()
	return player_data[param_name]


func set_player_ap(id: int, value: int) -> void:
	players[id]["ap"] = value


func add_player_ap(id: int, value: int) -> void:
	players[id]["ap"] += value

	if players[id]["ap"] < 0:
		players[id]["ap"] = 0

	if players[id]["ap"] > 999:
		players[id]["ap"] = 999


func use_player_ap(id: int, value: int) -> void:
	has_player_moved = true
	players[id]["ap"] -= value

	if players[id]["ap"] < 0:
		players[id]["ap"] = 0


func get_player_ap(id: int) -> int:
	return players[id]["ap"]


func use_current_player_ap(value: int) -> void:
	use_player_ap(current_player, value)


func add_current_player_ap(value: int) -> void:
	add_player_ap(current_player, value)


func can_current_player_afford(amount: int) -> bool:
	return get_current_ap() >= amount


func is_current_player_ai() -> bool:
	return get_current_param("type") == PLAYER_AI


func is_player_human(side: String) -> bool:
	var player_id: int = get_player_id_by_side(side)
	if player_id < 0:
		return false
	return players[player_id]["type"] == PLAYER_HUMAN


func is_current_player_alive() -> bool:
	return get_current_param("alive")


func is_current_player_active_peer(peer_id: int) -> bool:
	return get_current_param("peer_id") == peer_id


func is_non_observer_peer(peer_id: int) -> bool:
	for player_data: Dictionary[String, Variant] in players:
		if player_data["peer_id"] == peer_id:
			return true
	return false


func clear_peer_id(peer_id: int) -> void:
	var index: int = 0

	while index < players.size():
		if players[index]['peer_id'] == peer_id:
			players[index]['peer_id'] = null
			return
		index += 1


func has_free_peer() -> bool:
	for player_data: Dictionary[String, Variant] in players:
		if player_data["peer_id"] == null or player_data["peer_id"] == -1:
			return true
	return false


func assign_free_peer(peer_id: int) -> void:
	var index: int = 0

	while index < players.size():
		if players[index]['peer_id'] == null or players[index]['peer_id'] == -1:
			players[index]['peer_id'] = peer_id
			return
		index += 1


func eliminate_player(side: String) -> void:
	var index: int = 0

	while index < players.size():
		if players[index]['side'] == side:
			players[index]['alive'] = false
			return
		index += 1


func revive_player(side: String) -> void:
	revive_player_by_id(get_player_id_by_side(side))


func revive_player_by_id(id: int) -> void:
	players[id]['alive'] = true


func count_alive_players() -> int:
	var amount: int = 0

	for player: Dictionary[String, Variant] in players:
		if player["alive"]:
			amount += 1

	return amount


func count_alive_teams() -> int:
	var amount: Dictionary[int, bool] = {}
	var team: int

	for player: Dictionary[String, Variant] in players:
		if player["alive"]:
			team = get_player_team(player["side"])
			amount[team] = true

	return amount.size()


func has_current_player_a_hero() -> bool:
	return get_current_heroes().size() > 0


func has_side_a_hero(side: String) -> bool:
	return players[get_player_id_by_side(side)]['heroes'].size() > 0


func add_hero_for_player(id: int, hero: HeroUnit) -> void:
	players[id]["heroes"][hero.get_instance_id()] = hero


func get_heroes_for_player(id: int) -> Array[HeroUnit]:
	var output: Array[HeroUnit] = []
	for hero: HeroUnit in players[id]["heroes"].values():
		output.append(hero)
	return output


func add_hero_for_side(side: String, hero: HeroUnit) -> void:
	add_hero_for_player(get_player_id_by_side(side), hero)


func get_heroes_for_side(side: String) -> Array[HeroUnit]:
	var side_id: int = get_player_id_by_side(side)
	if side_id == -1:
		return []
	return get_heroes_for_player(side_id)


func auto_set_hero(hero: HeroUnit) -> void:
	add_hero_for_side(hero.side, hero)


func add_current_hero(hero: HeroUnit) -> void:
	add_hero_for_player(current_player, hero)


func clear_hero_for_player(id: int, hero: HeroUnit) -> void:
	if id == -1 or hero == null:
		return

	players[id]["heroes"].erase(hero.get_instance_id())


func clear_current_hero(hero: HeroUnit) -> void:
	clear_hero_for_player(current_player, hero)


func clear_hero_for_side(side: String, hero: HeroUnit) -> void:
	clear_hero_for_player(get_player_id_by_side(side), hero)


func register_heroes(model: AbstractMapModel) -> void:
	var index: int = 0
	var heroes: Array[HeroUnit] = []

	while index < players.size():
		players[index]['heroes'] = {}
		heroes = model.get_player_heroes(players[index]['side'])
		for hero: HeroUnit in heroes:
			add_hero_for_player(index, hero)
		index += 1


func get_players_state_data() -> Array[Dictionary]:
	var state_data: Array[Dictionary] = []
	for player: Dictionary[String, Variant] in players:
		state_data.append({
			"type": player["type"],
			"side": player["side"],
			"team": player["team"],
			"ap" : player["ap"],
			"alive" : player["alive"],
			"peer_id" : player["peer_id"]
		})
	return state_data


func are_all_peers_present() -> bool:
	for player: Dictionary[String, Variant] in players:
		if player["type"] == "human" and (player["peer_id"] == null or player["peer_id"] <= 0):
			return false
	return true
