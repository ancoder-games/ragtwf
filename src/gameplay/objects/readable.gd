extends Area2D
class_name Readable

@export var text: Control

func _ready() -> void:
	monitorable = false
	monitoring = true
	collision_layer = 0
	collision_mask = 2 # players

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	if text: text.hide()

func _on_body_entered(body: Node) -> void:
	if body is Player:
		var player: Player = body
		if player.is_multiplayer_authority():
			if text: text.show()


func _on_body_exited(body: Node) -> void:
	if body is Player:
		var player: Player = body
		if player.is_multiplayer_authority():
			if text: text.hide()
