extends Node

@onready var character_create: CharacterCreate = %CharacterCreate
@onready var connecting: Connecting = %Connecting
@onready var connection_failed: Control = %ConnectionFailed
@onready var hud: HUD = %HUD
@onready var save_timer: Timer = %SaveTimer
@onready var thanks_anim: AnimationPlayer = %ThanksAnim

@onready var arena_area: Area2D = %ArenaArea

@onready var players: Node2D = %Players

func _ready() -> void:
	save_timer.timeout.connect(Saves.save)

	multiplayer.connected_to_server.connect(_on_connected_to_server)
	Network.network_error.connect(_on_connection_failed)

	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

	connecting.hide()

	if OS.has_feature("dedicated_server"):
		Network.start_server()
		save_timer.start()
	else:
		if Saves.fresh_save:
			await character_create.prompt_async()
			await connecting.appear()
		else:
			connecting.show()

		character_create.hide()
		Network.start_client(_get_server_url())

	arena_area.body_entered.connect(_on_arena_entered)
	arena_area.body_exited.connect(_on_arena_exited)

	Global.show_thanks.connect(thanks_anim.play.bind("show"))

func _get_server_url() -> String:
	const RELEASE_URL: String = "wss://ragtwf.ancoder.net:%d" % Network.PORT
	const DEBUG_URL: String = "ws://localhost:%d" % Network.PORT
	return RELEASE_URL if not OS.is_debug_build() else DEBUG_URL

func _on_connected_to_server() -> void:
	save_timer.start()
	
	Log.info("Connected to server!")
	# So the camera doesn't snap!
	await get_tree().process_frame
	connecting.disappear()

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

func _on_arena_entered(body: Node) -> void:
	if body is Player:
		var player: Player = body
		if player.is_multiplayer_authority():
			hud.boss_bar_appear()

func _on_arena_exited(body: Node) -> void:
	if body is Player:
		var player: Player = body
		if player.is_multiplayer_authority():
			hud.boss_bar_disappear()
