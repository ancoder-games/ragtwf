extends CharacterBody2D
class_name Player

## "Just use a state machine!"
# A hacker's favorite type of netcode

const PLAYER_SCENE: PackedScene = preload("uid://c8dcd0qqmulc2")

@export var speed: float = 75.0
@export var sprint_speed: float = 125.0
@export var username: String = "Player":
	set(value):
		username = value
		if is_node_ready(): username_label.text = username
@export var dead: bool = false:
	set(value): dead = value; _on_dead_state_change()

@onready var anim: AnimatedSprite2D = %AnimatedSprite2D
@onready var hand_anim: AnimatedSprite2D = %HandAnimations
@onready var camera: Camera = %Camera2D
@onready var username_label: Label = %Username
@onready var chat_label: Label = %ChatLabel
@onready var chat_anim: AnimationPlayer = %ChatAnimation
@onready var transform_sync: TransformSynchronizer = %TransformSynchronizer
@onready var revive_label: Label = %ReviveLabel
@onready var interact_area: Area2D = %InteractArea
@onready var chat_sfx: AudioStreamPlayer2D = %ChatSFX
@onready var step_sfx: AudioStreamPlayer2D = %StepSFX
@onready var refill_sfx: AudioStreamPlayer2D = %RefillSFX
@onready var attack_sfx: AudioStreamPlayer2D = %AttackSFX
@onready var hit_sfx: AudioStreamPlayer2D = %HurtSFX

var chat_queue: Array[String] = []
var chat_tween: Tween

var _dead_animation_played: bool = false

var hud_snap_animations: bool = true # so the hud does not play hp/water bar animations when player loads in

## Not synchronized
var health: int = 100:
	set(value): _on_health_change(value); health = clampi(value, 0, 100)
var water: int = 100:
	set(value): water = clampi(value, 0, 100)

## Static constructor for player scene
static func create(id: int) -> Player:
	var player: Player = PLAYER_SCENE.instantiate()
	player.name = str(id)
	return player

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _save() -> void:
	Saves.client_save.player_pos = position
	Saves.client_save.player_health = health
	Saves.client_save.player_water = water
	Saves.client_save.player_dead = dead

func _ready() -> void:
	Saves.before_save_client.connect(_save)
	if is_multiplayer_authority():
		Global.local_player = self

		username = Saves.client_save.username
		position = Saves.client_save.player_pos
		health = Saves.client_save.player_health
		water = Saves.client_save.player_water
		dead = Saves.client_save.player_dead

		camera.make_current()

func _exit_tree() -> void:
	if Global.local_player == self:
		Global.local_player = null

func _physics_process(_delta: float) -> void:
	if not is_multiplayer_authority(): return
	if dead: return
	if get_viewport().gui_get_focus_owner(): return # If interacting with UI

	var sprinting: bool = Input.is_action_pressed("sprint")
	var input_dir: Vector2 = Input.get_vector("left", "right", "up", "down")
	velocity = (sprint_speed if sprinting else speed) * input_dir

	camera.target_zoom = 3.95 if sprinting else 4.0

	_apply_anims(input_dir, sprinting)

	if Input.is_action_just_pressed("attack") and water >= 10:
		_attack.rpc()
	
	if Input.is_action_just_pressed("interact"):
		_interact()

	move_and_slide()

## Not synchronized
func _on_health_change(new: int) -> void:
	if new == health: return
	if hud_snap_animations: return
	if new <= 0: # died
		_died.rpc()
		camera.screen_shake(10, 0.05)
	elif new < health: # took damage
		camera.screen_shake(5, 0.05)
		_hurt.rpc()
	else:
		_hurt.rpc()

func _on_dead_state_change() -> void:
	if not is_node_ready(): return
	if not dead: _dead_animation_played = false
	if dead and not _dead_animation_played: _died(true)
	revive_label.visible = dead

func _apply_anims(input_dir: Vector2, sprinting: bool) -> void:
	if input_dir.x != 0:
		_set_flip(signf(input_dir.x) == -1)

	if input_dir != Vector2.ZERO:
		_play_animation.rpc("run", 1.5 if sprinting else 1.0)
	else:
		_play_animation.rpc("idle")

func _set_flip(flip: bool) -> void:
	anim.flip_h = flip
	hand_anim.flip_h = flip

func _interact() -> void:
	for body: Node in interact_area.get_overlapping_bodies():
		if body is Player:
			var player: Player = body
			if player != self and player.dead:
				player._revive.rpc()
				return # do not refill if already revived
		
		if body is Fountain:
			if water < 100:
				water = 100
				_refill.rpc()
				return # do not do next action if already revived (if i implement it)

@rpc("authority", "call_local", "reliable")
func _died(skip_anim: bool = false) -> void:
	_hurt()
	anim.play("death", 1.0, skip_anim)
	hand_anim.play("death", 1.0, skip_anim)

	if skip_anim:
		anim.pause()
		hand_anim.pause()
	
	_dead_animation_played = true
	
	if is_multiplayer_authority():
		dead = true

@rpc("authority", "call_local", "reliable")
func _sit() -> void:
	anim.play("sit")
	hand_anim.play("sit")

@rpc("authority", "call_local", "reliable")
func _refill() -> void:
	hand_anim.play("attack", -1.0, true)
	refill_sfx.play()

@rpc("authority", "call_local", "reliable")
func _hurt() -> void:
	anim.play("damage")
	hand_anim.play("damage")
	hit_sfx.play()

@rpc("authority", "call_local", "reliable")
func _attack() -> void:
	if is_multiplayer_authority():
		if hand_anim.animation != &"attack":
			hand_anim.play("attack")
			attack_sfx.play()
			await get_tree().create_timer(0.3).timeout
			water -= 10
	else:
		if hand_anim.animation != &"attack":
			hand_anim.play("attack")
			attack_sfx.play()

@rpc("any_peer", "call_remote", "reliable")
func _revive() -> void:
	if not is_multiplayer_authority(): return
	
	health = 100
	dead = false

@rpc("authority", "call_local", "reliable")
func _chat(text: String) -> void:
	# chat_label.text = text
	# chat_anim.stop()
	# chat_anim.play("chat")
	_display_chat(text)

@rpc("authority", "call_local", "reliable")
func _play_animation(anim_name: StringName, custom_speed: float = 1.0) -> void:
	if anim.animation == "run":
		step_sfx.pitch_scale = 1.25 * custom_speed
		if not step_sfx.playing: step_sfx.play()

	if anim.animation in ["run", "idle"] or not anim.is_playing():
		anim.play(anim_name, custom_speed)
	
	if hand_anim.sprite_frames.has_animation(anim_name) and (hand_anim.animation in ["run", "idle"] or not hand_anim.is_playing()):
		hand_anim.play(anim_name, custom_speed)
	else:
		hand_anim.play("none")

@rpc("any_peer", "call_remote", "reliable")
func damage(amount: int) -> void:
	if not is_multiplayer_authority(): return
	if multiplayer.get_remote_sender_id() != MultiplayerPeer.TARGET_PEER_SERVER: return

	health -= amount

func _display_chat(text: String) -> void:
	if chat_tween and chat_tween.is_valid():
		chat_tween.kill()
		chat_tween = null

	chat_anim.play("chat_begin")
	chat_label.text = text
	chat_tween = create_tween()
	chat_tween.tween_property(chat_label, "visible_ratio", 1.0, 0.05 * text.length()).from(0.0)
	chat_tween.tween_interval(minf(2.5, text.length() * 0.5)) # wait 0.5 second for every letter in the chat max 2.5 seconds
	chat_tween.finished.connect(chat_anim.play.bind("chat_end"), CONNECT_ONE_SHOT)

	for i: int in text.length():
		if chat_tween and chat_tween.is_valid():
			chat_sfx.play()
			await get_tree().create_timer(0.05).timeout
		else: break

func send_chat(text: String) -> void:
	_chat.rpc(text)
