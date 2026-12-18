extends Control
class_name HUD

@onready var chat_box: LineEdit = %ChatBox
@onready var hp_bar_under: TextureProgressBar = %HPUnder
@onready var hp_bar_over: TextureProgressBar = %HPOver
@onready var water_bar_under: TextureProgressBar = %WaterUnder
@onready var water_bar_over: TextureProgressBar = %WaterOver
@onready var water_bar_anim: AnimationPlayer = %WaterAnimation
@onready var boss_bar_anim: AnimationPlayer = %BossBarAnimation

@onready var boss_bar_under: TextureProgressBar = %BossBarUnder
@onready var boss_bar_over: TextureProgressBar = %BossBarOver
@onready var boss_bar_shield: TextureProgressBar = %BossBarShield

@onready var boss_music: AudioStreamPlayer = %BossMusic

func _ready() -> void:
	chat_box.text_submitted.connect(_on_chat)

	chat_box.focus_entered.connect(func() -> void: chat_box.placeholder_text = "Enter message...")
	chat_box.focus_exited.connect(func() -> void: chat_box.placeholder_text = "Press [T] to chat!")

func _on_chat(text: String) -> void:
	chat_box.release_focus()
	chat_box.text = ""

	var ascii: String = text.to_ascii_buffer().get_string_from_ascii()
	if ascii.replace(" ", "") == "": return # If message empty or invalid
	if Global.local_player != null:
		Log.info("[HUD] User submitted chat: %s" % ascii)
		Global.local_player.send_chat(ascii)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("chat"):
		if Global.local_player != null:
			Log.info("[HUD] User focused chat!")
			chat_box.grab_focus()
	
	if Global.local_player != null:
		if event.is_action_pressed("attack") and Global.local_player.water < 10:
			water_bar_anim.play("water_out")

func snap(current: float, target: float, diff: float) -> float:
	return target if abs(target - current) < diff else current

func boss_bar_appear() -> void:
	boss_bar_anim.play("appear")

func boss_bar_disappear() -> void:
	boss_bar_anim.play("disappear")


func _process(delta: float) -> void:
	# unoptimized core:
	if Global.local_player != null:
		var health: float = Global.local_player.health

		if hp_bar_over.value < health:
			hp_bar_over.value = snap(lerpf(hp_bar_over.value, health, 5.0 * delta), health, 0.01)
		else:
			hp_bar_over.value = health

		# if hp_bar_under.value < health:
		#     hp_bar_under.value = health
		# else:
		hp_bar_under.value = snap(lerpf(hp_bar_under.value, health, 5.0 * delta), health, 0.01)


		var water: float = Global.local_player.water

		if water_bar_over.value < water:
			water_bar_over.value = snap(lerpf(water_bar_over.value, water, 5.0 * delta), water, 0.01)
		else:
			water_bar_over.value = water

		# if water_bar_under.value < water:
		#     water_bar_under.value = water
		# else:
		water_bar_under.value = snap(lerpf(water_bar_under.value, water, 5.0 * delta), water, 0.01)

		if Global.local_player.hud_snap_animations: # Snap values once and skip animations
			Global.local_player.hud_snap_animations = false
			
			hp_bar_over.value = health
			hp_bar_under.value = health

			water_bar_over.value = water
			water_bar_under.value = water

	if Global.robot != null:
		var health: float = (float(Global.robot.health) / Global.robot.MAX_HEALTH) * 100
		var shield: float = (float(Global.robot.shield) / Global.robot.MAX_HEALTH) * 100

		if boss_bar_over.value < health:
			boss_bar_over.value = snap(lerpf(boss_bar_over.value, health, 3.0 * delta), health, 0.01)
		else:
			boss_bar_over.value = health

		# if boss_bar_under.value < health:
		#     boss_bar_under.value = health
		# else:
		boss_bar_under.value = snap(lerpf(boss_bar_under.value, health, 3.0 * delta), health, 0.01)
		boss_bar_shield.value = snap(lerpf(boss_bar_shield.value, shield, 3.0 * delta), shield, 0.01)

		if Global.robot.skip_bar_animation: # Snap values once and skip animations
			Global.robot.skip_bar_animation = false
			
			boss_bar_over.value = health
			boss_bar_under.value = health

			boss_bar_shield.value = shield

	if (Global.robot != null and Global.robot.dead) or Global.local_player == null:
		boss_music.stop()
	elif (Global.robot != null and not Global.robot.dead) and Global.local_player != null and not boss_music.playing:
		boss_music.play()
