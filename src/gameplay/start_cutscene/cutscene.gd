extends Node2D

@onready var username: Label = %Username

func _ready() -> void:
	username.text = Saves.client_save.username if Saves.client_save.username != "" else "You"
