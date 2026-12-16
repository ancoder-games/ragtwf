extends Node
class_name TransformSynchronizer

@export var target: Node2D
@export var time_between_sync: float = 1.0 / 20.0

var _sync_timer: float = 0.0
var _do_teleport: bool = false
var _last_sync_pos: Vector2 = Vector2.ZERO
var _initial_sync: bool = true

func teleport() -> void:
	_do_teleport = true

func _ready() -> void:
	if target == null:
		target = get_parent()
	
	_last_sync_pos = target.global_position

func _synchronize_transform() -> void:
	if _do_teleport:
		_sync_teleport_recieved.rpc(target.global_position)
	else:
		_sync_recieved.rpc(target.global_position)

	_do_teleport = false

@rpc("authority", "call_remote", "unreliable_ordered")
func _sync_recieved(pos: Vector2) -> void:
	_sync_pos(pos, false)

@rpc("authority", "call_remote", "reliable")
func _sync_teleport_recieved(pos: Vector2) -> void:
	_sync_pos(pos, true)

func _sync_pos(pos: Vector2, do_teleport: bool) -> void:
	_last_sync_pos = pos
	if do_teleport or _initial_sync:
		target.global_position = pos
		_initial_sync = false

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority(): return
	_sync_timer += delta
	if _sync_timer >= time_between_sync:
		_sync_timer -= time_between_sync
		_synchronize_transform()

func _process(delta: float) -> void:
	if is_multiplayer_authority(): return
	target.global_position = target.global_position.lerp(_last_sync_pos, 10.0 * delta)