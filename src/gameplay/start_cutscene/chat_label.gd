extends Label

@export var chat_anim: AnimationPlayer
@export var talk_sfx: AudioStreamPlayer2D
@export var speed: float = 0.05

var chat_tween: Tween

func display(chat: String) -> void:
	if chat_tween and chat_tween.is_valid():
		chat_tween.kill()
		chat_tween = null

	chat_anim.play("chat_begin")
	text = chat
	chat_tween = create_tween()
	chat_tween.tween_property(self, "visible_ratio", 1.0, speed * chat.length()).from(0.0)
	chat_tween.tween_interval(minf(2.5, chat.length() * 0.5)) # wait 0.5 second for every letter in the chat max 2.5 seconds
	chat_tween.finished.connect(chat_anim.play.bind("chat_end"), CONNECT_ONE_SHOT)

	for i: int in chat.length():
		if chat_tween and chat_tween.is_valid():
			talk_sfx.play()
			await get_tree().create_timer(speed).timeout
		else: break
