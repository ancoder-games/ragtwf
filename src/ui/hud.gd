extends Control
class_name HUD

@onready var chat_box: LineEdit = %ChatBox
@onready var hp_bar_under: TextureProgressBar = %HPUnder
@onready var hp_bar_over: TextureProgressBar = %HPOver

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

func _process(delta: float) -> void:
    # unoptimization core:
    if Global.local_player:
        hp_bar_over.value = Global.local_player.health
        hp_bar_under.value = lerpf(hp_bar_under.value, Global.local_player.health, 5.0 * delta)
        if hp_bar_under.value - hp_bar_over.value < 1.0: hp_bar_under.value = hp_bar_over.value
