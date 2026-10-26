class_name MultiplayerMenu
extends BaseMenuPanel

@onready var main_panel: Control = $"widgets/main"
@onready var address_panel: Control = $"widgets/address"
@onready var nickname_input: LineEdit = $"widgets/main/nickname"

@onready var create_button: TextureButton = $"widgets/main/create_button"

@onready var back_button: TextureButton = $"widgets/back_button"
@onready var connect_button: TextureButton = $"widgets/address/connect_button"
@onready var connect_input: LineEdit = $"widgets/address/address"
@onready var connect_port: LineEdit = $"widgets/address/port"
@onready var connect_message: Label = $"widgets/address/message"

@onready var settings: GameSettings = $"/root/Settings"
@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"
@onready var autodiscovery: AutodiscoveryClass = $"/root/Autodiscovery"

@onready var server_panels: Array[MultiplayerServer] = [
	$"widgets/address/server_panel_0",
	$"widgets/address/server_panel_1",
	$"widgets/address/server_panel_2",
	$"widgets/address/server_panel_3",
]

var connection_busy: bool = false


func _ready() -> void:
	super._ready()
	nickname_input.set_text(settings.get_option("nickname"))
	connect_input.set_text(settings.get_option("last_used_ip"))
	connect_port.set_text(settings.get_option("last_used_port"))

	multiplayer_srv.connection_failed.connect(_on_connection_failed)
	multiplayer_srv.connection_success.connect(_on_connection_success)
	autodiscovery.scanned_server.connect(_on_server_found)

	for panel: MultiplayerServer in server_panels:
		panel.server_selected.connect(_connect_to_server)


func show_panel() -> void:
	super.show_panel()
	_switch_to_main_panel()


func _on_back_button_pressed() -> void:
	super._on_back_button_pressed()

	if connection_busy:
		return

	if address_panel.is_visible():
		_switch_to_main_panel()
	else:
		main_menu.close_multiplayer()

	autodiscovery.abort_lan_scan()


func _switch_to_main_panel() -> void:
	address_panel.hide()
	main_panel.show()
	await get_tree().create_timer(0.1).timeout
	create_button.grab_focus()


func _switch_to_connect_panel() -> void:
	connect_message.set_text("")
	main_panel.hide()
	address_panel.show()
	for panel: MultiplayerServer in server_panels:
		panel.hide()
	autodiscovery.scan_lan_servers()
	await get_tree().create_timer(0.1).timeout
	connect_button.grab_focus()


func _on_create_button_pressed() -> void:
	audio.play("menu_click")
	main_menu.open_multiplayer_picker()


func _on_join_button_pressed() -> void:
	audio.play("menu_click")
	_switch_to_connect_panel()


func _on_nickname_focus_exited() -> void:
	settings.set_option("nickname", nickname_input.get_text())


func _on_address_focus_exited() -> void:
	settings.set_option("last_used_ip", connect_input.get_text())


func _on_port_focus_exited() -> void:
	settings.set_option("last_used_port", connect_port.get_text())


func _on_connect_button_pressed() -> void:
	audio.play("menu_click")
	_connect_to_server(connect_input.get_text(), connect_port.get_text().to_int())


func _connect_to_server(address: String, port: int) -> void:
	if connection_busy:
		return

	connection_busy = true
	connect_message.set_text(tr("TR_CONNECTING"))
	var error: Error = multiplayer_srv.connect_server(address, port)
	if error:
		connection_busy = false
		connect_message.set_text(tr("TR_CONNECTION_ERROR"))


func _on_connection_success() -> void:
	connection_busy = false
	_switch_to_main_panel()
	autodiscovery.abort_lan_scan()
	main_menu.open_multiplayer_lobby()


func _on_connection_failed() -> void:
	connection_busy = false
	connect_message.set_text(tr("TR_CONNECTION_ERROR"))


func _on_server_found() -> void:
	var amount: int = server_panels.size()

	if autodiscovery.scanned_servers.size() < server_panels.size():
		amount = autodiscovery.scanned_servers.size()

	for index: int in amount:
		server_panels[index].set_labels(
			autodiscovery.scanned_servers[index]["server_ip"] + ":" + str(autodiscovery.scanned_servers[index]["port"]) + " - " + autodiscovery.scanned_servers[index]["map"],
			autodiscovery.scanned_servers[index]["players"]
		)
		server_panels[index].address = autodiscovery.scanned_servers[index]["server_ip"]
		server_panels[index].port = autodiscovery.scanned_servers[index]["port"]
		if autodiscovery.scanned_servers[index]["joinable"]:
			server_panels[index].join_button.show()
		else:
			server_panels[index].join_button.hide()
		server_panels[index].show()
