extends Control
class_name Connecting

@onready var anim: AnimationPlayer = %AnimationPlayer

func disappear() -> void:
	# This is so there is no screen flash
	# Definition of duct tape:
	await get_tree().create_timer(0.1).timeout
	anim.play("disappear")

func appear() -> void:
	anim.play("appear")
	await anim.animation_finished