extends Node

@onready var character_create: CharacterCreate = %CharacterCreate
@onready var connecting: Control = %Connecting
@onready var connection_failed: Control = %ConnectionFailed
@onready var player_spawn_point: Marker2D = %PlayerSpawnPoint

@onready var players: Node2D = %Players

func _ready() -> void:
	Global.spawn_point = player_spawn_point

	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)

	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

	if OS.has_feature("dedicated_server"):
		Network.start_server()
	else:
		await character_create.prompt_async()
		connecting.show()
		Network.start_client(_get_server_url())

func _get_server_url() -> String:
	const RELEASE_URL: String = "wss://:%d" % Network.PORT
	const DEBUG_URL: String = "ws://localhost:%d" % Network.PORT
	return RELEASE_URL if not OS.is_debug_build() else DEBUG_URL

func _on_connected_to_server() -> void:
	Log.info("Connected to server!")
	# So the camera doesn't snap!
	await get_tree().process_frame
	connecting.hide()

func _on_connection_failed() -> void:
	connection_failed.show()

func _on_peer_connected(id: int) -> void:
	if not multiplayer.is_server(): return
	
	var player: Player = Player.create(id)
	players.add_child(player)

func _on_peer_disconnected(id: int) -> void:
	if not multiplayer.is_server(): return
	
	var player: Player = players.get_node_or_null(str(id))
	if player != null:
		player.queue_free()
