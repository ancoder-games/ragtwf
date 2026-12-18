extends Resource
class_name ServerSave

@export var boss_position: Vector2 = Vector2.ZERO
@export var boss_death: bool = false
@export var boss_shield_activated: bool = false
@export var boss_health: int = Robot.MAX_HEALTH
@export var boss_shield: int = 0