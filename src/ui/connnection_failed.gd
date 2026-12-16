extends Control

@onready var reconnect: Button = %Reconnect

func _ready() -> void:
	reconnect.pressed.connect(get_tree().reload_current_scene)