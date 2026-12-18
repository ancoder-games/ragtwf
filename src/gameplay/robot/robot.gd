extends CharacterBody2D
class_name Robot

# should make this a state but too late for that now
@export var dead: bool = false:
	set(value):
		dead = value; _on_dead_state_change()

const MAX_HEALTH: int = 23550 * 4
# const MAX_HEALTH: int = 100

@export var health: int = MAX_HEALTH:
	set(value):
		if value == health: return
		_on_health_change(clampi(value, 0, MAX_HEALTH))
		health = clampi(value, 0, MAX_HEALTH)

@export var shield: int = 0:
	set(value):
		if value == shield: return
		_on_shield_change(clampi(value, 0, MAX_HEALTH))
		shield = clampi(value, 0, MAX_HEALTH);

@export var state: State = State.IDLE:
	set(value):
		if value == state: return
		_state_changed(value, state)
		state = value

@onready var collider: CollisionShape2D = %CollisionShape2D
@onready var collider2: CollisionShape2D = %CollisionShape2D2
@onready var collider3: CollisionShape2D = %CollisionShape2D3
@onready var anim: AnimatedSprite2D = %AnimatedSprite2D
@onready var death_sequence: AnimationPlayer = %DeathSequence
@onready var teleport_sequence: AnimationPlayer = %TeleportSequence
@onready var hit_flash: AnimationPlayer = %HitFlash
@onready var hurt_sfx: AudioStreamPlayer2D = %HurtSFX
@onready var shield_sfx: AudioStreamPlayer2D = %ShieldSFX
@onready var shield_gen_sfx: AudioStreamPlayer2D = %ShieldGenSFX
@onready var attack_sfx: AudioStreamPlayer2D = %AttackSFX
@onready var hurtbox: Area2D = %Hurtbox
@onready var hitbox: Area2D = %Hitbox

var played_dead_animation: bool = false
var skip_bar_animation: bool = true
var shield_activated: bool = false

enum State {
	DEFENSIVE,
	IDLE,
	TELEPORT,
	ATTACK1
}

var boss_intensity: float:
	get():
		return 1.0 - (float(health) / MAX_HEALTH)

func _state_changed(new: State, old: State) -> void:
	if dead: return

	match old:
		State.TELEPORT:
			_state_exited_teleport()

	match new:
		State.IDLE:
			_state_entered_idle()
		State.TELEPORT:
			_state_entered_teleport()
		State.DEFENSIVE:
			_state_entered_defensive()
		State.ATTACK1:
			_state_entered_attack1()

func _state_entered_idle() -> void:
	anim.play("idle")
	await get_tree().create_timer(randf_range(5.0 - (4.0 * boss_intensity), 10.0 - (7.0 * boss_intensity))).timeout
	if randi_range(0, 1) == 0: # i should wrap this in is_multiplayer_authority() == true, but it won't matter
		_switch_state_if(State.IDLE, State.TELEPORT)
	else:
		_switch_state_if(State.IDLE, State.ATTACK1)

func _state_entered_attack1() -> void:
	anim.play("attack1_begin")
	await anim.animation_finished
	attack_sfx.play()
	_shake_local_player(10, 0.05)
	_damage_players()
	await get_tree().create_timer(0.5).timeout
	_shake_local_player(10, 0.05)
	anim.play("attack1_end")
	await anim.animation_finished
	_switch_state_if(State.ATTACK1, State.IDLE)

func _shake_local_player(intensity: int, time: float) -> void:
	if Global.local_player != null and (Global.local_player.global_position - global_position).length_squared() <= (200 * 200): Global.local_player.camera.screen_shake(intensity, time)

func _damage_players() -> void:
	if not is_multiplayer_authority(): return
	for body: Node in hitbox.get_overlapping_bodies():
		if body is Player:
			var player: Player = body
			player.damage.rpc(10 + int(20 * boss_intensity))
	
func _state_entered_teleport() -> void:
	anim.play("idle")
	teleport_sequence.play("teleport_sequence")
	await teleport_sequence.animation_finished

	if is_multiplayer_authority():
		global_position = Vector2(randf_range(-175.0, 175.0), randf_range(-82.0, 93.0))

	teleport_sequence.play_backwards("teleport_sequence")
	await teleport_sequence.animation_finished
	_switch_state_if(State.TELEPORT, State.IDLE)

func _state_exited_teleport() -> void:
	teleport_sequence.play("RESET")

func _state_entered_defensive() -> void:
	anim.play("defensive_begin")
	await anim.animation_finished

	shield_gen_sfx.play()

	if is_multiplayer_authority():
		shield = int(float(MAX_HEALTH) / 2)
		shield_activated = true

	await get_tree().create_timer(3.0).timeout

	anim.play("defensive_end")
	await anim.animation_finished

	_switch_state_if(State.DEFENSIVE, State.IDLE)

func _switch_state(new: State) -> void:
	if dead: return
	if is_multiplayer_authority(): state = new

func _switch_state_if(state_is: State, new: State) -> void:
	if not state == state_is: return
	if is_multiplayer_authority(): _switch_state(new)

func _save() -> void:
	Saves.server_save.boss_position = position
	Saves.server_save.boss_health = health
	Saves.server_save.boss_shield = shield
	Saves.server_save.boss_death = dead
	Saves.server_save.boss_shield_activated = shield_activated

func _ready() -> void:
	Saves.before_save_server.connect(_save)
	
	Global.robot = self

	if is_multiplayer_authority():
		position = Saves.server_save.boss_position
		health = Saves.server_save.boss_health
		shield = Saves.server_save.boss_shield
		dead = Saves.server_save.boss_death
		shield_activated = Saves.server_save.boss_shield_activated

	_state_changed(state, state)

func _show_thanks() -> void:
	Global.show_thanks.emit()

func _physics_process(_delta: float) -> void:
	if not is_multiplayer_authority(): return
	if dead: return

	_check_attacks()

	anim.flip_h = position.x > 0
	
func _check_attacks() -> void:
	var bodies: Array[Node2D] = hurtbox.get_overlapping_bodies()
	for body: Node in bodies:
		if body is Player:
			var player: Player = body
			if player.hand_anim.animation == "attack": # cooked
				damage(1)

func _on_dead_state_change() -> void:
	collider.disabled = dead
	collider2.disabled = dead
	collider3.disabled = dead

	if dead and not played_dead_animation:
		anim.play("death", 1.0, true)
		anim.pause()

func _on_health_change(new: int) -> void:
	if new < health:
		hit_flash.play("flash")
		hurt_sfx.play()
		
	if not is_multiplayer_authority(): return
	if dead: return
	if health <= 0:
		_died.rpc()
		dead = true
		return

	if health <= float(MAX_HEALTH) / 2 and not shield_activated:
		state = State.DEFENSIVE

func _on_shield_change(new: int) -> void:
	if new < shield:
		hit_flash.play("shield")
		shield_sfx.play()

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
