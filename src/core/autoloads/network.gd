extends Node

const PORT: int = 54321

var peer: WebSocketMultiplayerPeer

signal network_error

func _ready() -> void:
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func start_server() -> Error:
	peer = WebSocketMultiplayerPeer.new()
	var err: Error = peer.create_server(PORT)
	Log.info("[Network] Server start %s!" % error_string(err))
	if err != OK:
		return err

	multiplayer.multiplayer_peer = peer
	
	if OS.is_debug_build(): push_warning("This session is a [SERVER]")
	return OK

func start_client(server_url: String) -> Error:
	peer = WebSocketMultiplayerPeer.new()
	var err: Error = peer.create_client(server_url)
	Log.info("[Network] Client start %s!" % error_string(err))
	if err != OK:
		network_error.emit()
		return err

	multiplayer.multiplayer_peer = peer

	if OS.is_debug_build(): push_warning("This session is a [CLIENT]")
	return OK

func _on_connection_failed() -> void:
	Log.info("[Network] Client connection failed!")
	network_error.emit()

func _on_server_disconnected() -> void:
	Log.info("[Network] Client disconnected from server!")
	network_error.emit()
