extends CharacterBody2D
class_name Robot

@export var dead: bool = false:
	set(value):
		dead = value; _on_dead_state_change()

const MAX_HEALTH: int = 23550
# const MAX_HEALTH: int = 100

@export var health: int = MAX_HEALTH:
	set(value): health = clamp(value, 0, MAX_HEALTH); _on_health_change()

@export var shield: int = 0:
	set(value): shield = clamp(value, 0, MAX_HEALTH);

@onready var collider: CollisionShape2D = %CollisionShape2D
@onready var anim: AnimatedSprite2D = %AnimatedSprite2D
@onready var death_sequence: AnimationPlayer = %DeathSequence

var played_dead_animation: bool = false
var skip_bar_animation: bool = true

func _ready() -> void:
	Global.robot = self

func _show_thanks() -> void:
	Global.show_thanks.emit()

func _physics_process(_delta: float) -> void:
	if not is_multiplayer_authority(): return
	if dead: return

func _on_dead_state_change() -> void:
	collider.disabled = dead

	if dead and not played_dead_animation:
		anim.play("death", 1.0, true)
		anim.pause()

func _on_health_change() -> void:
	if not is_multiplayer_authority(): return
	if not dead and health <= 0:
		_died.rpc()
		dead = true

@rpc("authority", "call_remote", "reliable")
func _died() -> void:
	played_dead_animation = true
	death_sequence.play("death_sequence")

func damage(amount: int) -> void:
	if amount > shield:
		amount -= shield
		shield = 0
		health -= amount
	else:
		shield -= amount

func _on_timer_timeout() -> void:
	if not is_multiplayer_authority(): return
	damage(1000)