extends Node

const PORT: int = 54321

## Emitted whenever a disruption in connection to server occurs. Even if connection a has already been established.
signal client_connection_failed

var peer: WebSocketMultiplayerPeer

func _ready() -> void:
	multiplayer.connection_failed.connect(client_connection_failed.emit)
	multiplayer.server_disconnected.connect(client_connection_failed.emit)

func start_server() -> Error:
	peer = WebSocketMultiplayerPeer.new()
	var err: Error = peer.create_server(PORT)
	if err != OK:
		return err

	return OK

func start_client(server_url: String) -> Error:
	peer = WebSocketMultiplayerPeer.new()
	var err: Error = peer.create_client(server_url)
	if err != OK:
		client_connection_failed.emit()
		return err

	return OK