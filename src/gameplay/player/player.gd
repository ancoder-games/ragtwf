extends CharacterBody2D
class_name Player

const PLAYER_SCENE: PackedScene = preload("uid://c8dcd0qqmulc2")

@export var speed: float = 75.0
@export var username: String = "Player":
	set(value):
		username = value
		if is_node_ready(): username_label.text = username

@onready var anim: AnimatedSprite2D = %AnimatedSprite2D
@onready var hand_anim: AnimatedSprite2D = %HandAnimations
@onready var camera: Camera2D = %Camera2D
@onready var username_label: Label = %Username
@onready var transform_sync: TransformSynchronizer = %TransformSynchronizer


## Static constructor for player scene
static func create(id: int) -> Player:
	var player: Player = PLAYER_SCENE.instantiate()
	player.name = str(id)
	return player

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	if is_multiplayer_authority():
		global_position = Global.spawn_point.global_position
		transform_sync.teleport()

		username = Global.username
		camera.make_current()

func _physics_process(_delta: float) -> void:
	if not is_multiplayer_authority(): return

	var input_dir: Vector2 = Input.get_vector("left", "right", "up", "down")
	velocity = speed * input_dir

	_apply_anims(input_dir)

	if Input.is_action_just_pressed("attack"):
		_attack.rpc()
	
	move_and_slide()

func _apply_anims(input_dir: Vector2) -> void:
	if input_dir.x != 0:
		set_flip(signf(input_dir.x) == -1)

	if input_dir != Vector2.ZERO:
		play_animation.rpc("run")
	else:
		play_animation.rpc("idle")

func set_flip(flip: bool) -> void:
	anim.flip_h = flip
	hand_anim.flip_h = flip

@rpc("authority", "call_local", "reliable")
func _attack() -> void:
	hand_anim.play("attack")

@rpc("authority", "call_local", "reliable")
func play_animation(anim_name: StringName) -> void:
	anim.play(anim_name)
	
	if hand_anim.sprite_frames.has_animation(anim_name) and (hand_anim.animation in ["run", "idle"] or not hand_anim.is_playing()):
		hand_anim.play(anim_name)
	else:
		hand_anim.play("none")
