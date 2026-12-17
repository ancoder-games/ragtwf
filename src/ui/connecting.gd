extends Control
class_name Connecting

func disappear() -> void:
	# This is so there is no screen flash
	# Definition of duct tape:
	await get_tree().create_timer(0.1).timeout
	hide()