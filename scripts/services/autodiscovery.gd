class_name AutodiscoveryClass
extends Node


const SCAN_TIME: int = 5

signal scanned_server

@onready var settings: GameSettings = $"/root/Settings"
@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"

var client: PacketPeerUDP
var server: UDPServer

var scanned_servers: Array[Dictionary] = []

var is_scanning: bool = false
var is_servering: bool = false


func scan_lan_servers() -> void:
	scanned_servers = []

	client = PacketPeerUDP.new()
	client.set_broadcast_enabled(true)
	client.set_dest_address("255.255.255.255", settings.get_option("discovery_port"))
	client.put_var({'type':'get_server'})
	get_tree().create_timer(SCAN_TIME).timeout.connect(abort_lan_scan)

	is_scanning = true


func start_autodiscovery_server() -> void:
	server = UDPServer.new()
	server.listen(settings.get_option("discovery_port"),'0.0.0.0')
	is_servering = true


func stop_autodiscovery_server() -> void:
	if server != null:
		server.stop()
	server = null
	is_servering = false


func _process(_delta: float) -> void:
	if is_scanning:
		if client.get_available_packet_count() > 0:
			var data: Dictionary[String, Variant] = Dict.map_variant(client.get_packet().decode_var(0))
			var server_ip: String = client.get_packet_ip()
			data['server_ip'] = server_ip
			scanned_servers.append(data)
			scanned_server.emit()

	if is_servering:
		server.poll()
		if server.is_connection_available():
			var peer: PacketPeerUDP = server.take_connection()
			if peer.get_packet().decode_var(0)['type'] == 'get_server':
				peer.put_var({
					"port": settings.get_option("game_port"),
					"map": multiplayer_srv.selected_map,
					"players": str(multiplayer_srv.players.size()) + "/" + str(multiplayer_srv.player_limit + 1),
					"joinable": multiplayer_srv.players.size() < multiplayer_srv.player_limit + 1
				})


func abort_lan_scan() -> void:
	is_scanning = false
	if client != null:
		client.close()
	client = null
