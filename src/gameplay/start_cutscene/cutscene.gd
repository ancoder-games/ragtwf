extends Node2D
class_name Cutscene

## Cutscene, press "F6" and use "R" to replay

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_restart_cutscene") and get_tree().current_scene == self: # only restart if this is the current scene (run in godot editor with F6)
		get_tree().reload_current_scene()