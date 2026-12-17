extends Control
class_name HUD

@onready var chat_box: LineEdit = %ChatBox

func _ready() -> void:
    chat_box.text_submitted.connect(_on_chat)

func _on_chat(text: String) -> void:
    chat_box.release_focus()
    chat_box.text = ""

    var ascii: String = text.to_ascii_buffer().get_string_from_ascii()
    if ascii.replace(" ", "") == "": return # If message empty or invalid
    if Global.local_player:
        Log.info("[HUD] User submitted chat: %s" % ascii)
        Global.local_player.send_chat(ascii)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("chat"):
        if Global.local_player:
            Log.info("[HUD] User focused chat!")
            chat_box.grab_focus()
