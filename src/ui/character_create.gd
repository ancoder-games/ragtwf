extends Control
class_name CharacterCreate

signal prompt_done

@onready var username_input: LineEdit = %UsernameInput
@onready var error_label: Label = %ErrorText
@onready var continue_button: Button = %Continue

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
	Saves.client_save.username = username_input.text.to_ascii_buffer().get_string_from_ascii() # Remove illegal chars and replace with space
	prompt_done.emit()
