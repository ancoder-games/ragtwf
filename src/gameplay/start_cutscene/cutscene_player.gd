extends Control
class_name CutscenePlayer

## CutscenePlayer, press "F6" and use "R" to replay

@export var anim: AnimationPlayer

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_restart_cutscene") and get_tree().current_scene == self: # only restart if this is the current scene (run in godot editor with F6)
		get_tree().reload_current_scene()

	if event.is_action_pressed("debug_fast_cutscene") and OS.is_debug_build():
		Engine.time_scale = 4.0

	if event.is_action_released("debug_fast_cutscene") and OS.is_debug_build():
		Engine.time_scale = 1.0

func _exit_tree() -> void:
	if OS.is_debug_build(): Engine.time_scale = 1.0