extends Control
class_name CharacterCreate

signal prompt_done

@export var cutscene_player: PackedScene
@export var show_cutscene: bool = true

@onready var username_input: LineEdit = %UsernameInput
@onready var error_label: Label = %ErrorText
@onready var continue_button: Button = %Continue
@onready var cutscene_container: Control = %CutsceneContainer
@onready var anim: AnimationPlayer = %AnimationPlayer

func _ready() -> void:
	continue_button.pressed.connect(_on_continue_pressed)
	username_input.text_submitted.connect(func(_new_text: String) -> void: _on_continue_pressed())

	error_label.hide()

func prompt_async() -> void:
	show()
	username_input.grab_focus()
	await prompt_done
	hide()

func _validate_input() -> bool:
	var input: String = username_input.text
	if input.length() < 3:
		_set_error("Too short!")
		return false
	if input.length() > 10:
		_set_error("Too long!")
		return false
	return true

func _set_error(error: String) -> void:
	error_label.show()
	error_label.text = error

func _on_continue_pressed() -> void:
	username_input.grab_focus()
	Log.info("User submitted username.")
	if not _validate_input(): return
	continue_button.disabled = true
	Saves.client_save.username = username_input.text.to_ascii_buffer().get_string_from_ascii() # Remove illegal chars and replace with space
	
	if show_cutscene:
		await _show_cutscene()

	Saves.save() # Save so that even if the user fails to connect to the server, they won't have to watch the cutscene again
	prompt_done.emit()

func _show_cutscene() -> void:
	var cutscene: CutscenePlayer = cutscene_player.instantiate()
	cutscene_container.add_child(cutscene)

	anim.play("reveal_cutscene")
	await cutscene.anim.animation_finished
	get_tree().create_timer(0.1).timeout.connect(cutscene.queue_free, CONNECT_ONE_SHOT)
