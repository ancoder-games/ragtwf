extends CharacterBody2D

@export var speed: float = 75.0

@onready var anim: AnimatedSprite2D = %AnimatedSprite2D
@onready var hand_anim: AnimatedSprite2D = %HandAnimations

var next_hand_animation: StringName

func _ready() -> void:
	hand_anim.animation_finished.connect(_on_hand_anim_finished)

func _physics_process(_delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("left", "right", "up", "down")
	velocity = speed * input_dir

	_apply_anims(input_dir)

	if Input.is_action_just_pressed("attack"):
		hand_anim.play("attack")
	
	move_and_slide()

func _apply_anims(input_dir: Vector2) -> void:
	if input_dir.x != 0:
		set_flip(signf(input_dir.x) == -1)

	if input_dir != Vector2.ZERO:
		play_animation("run")
	else:
		play_animation("idle")

func set_flip(flip: bool) -> void:
	anim.flip_h = flip
	hand_anim.flip_h = flip

func play_animation(anim_name: StringName) -> void:
	if anim.animation == anim_name: return
	anim.play(anim_name)
	
	next_hand_animation = anim_name
	if hand_anim.sprite_frames.has_animation(anim_name) and not hand_anim.is_playing():
		hand_anim.play(anim_name)
	else:
		hand_anim.play("none")

func _on_hand_anim_finished() -> void:
	if hand_anim.sprite_frames.has_animation(next_hand_animation):
		hand_anim.play(next_hand_animation)