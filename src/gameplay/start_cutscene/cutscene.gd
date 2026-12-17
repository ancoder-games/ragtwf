extends Node2D
class_name Cutscene

@onready var username: Label = %Username

## Cutscene, press "F6" and use "R" to replay

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_restart_cutscene") and get_tree().current_scene == self: # only restart if this is the current scene (run in godot editor with F6)
		get_tree().reload_current_scene()

	if event.is_action_pressed("debug_fast_cutscene") and get_tree().current_scene == self:
		Engine.time_scale = 4.0

	if event.is_action_released("debug_fast_cutscene") and get_tree().current_scene == self:
		Engine.time_scale = 1.0

func _ready() -> void:
	username.text = Saves.client_save.username if Saves.client_save.username != "" else "You"