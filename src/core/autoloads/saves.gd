extends Node

const SERVER_SAVE_PATH: String = "user://server.dat"
const CLIENT_SAVE_PATH: String = "user://client.dat"

signal before_save_server
signal before_save_client

var server_save: ServerSave = ServerSave.new()
var client_save: ClientSave = ClientSave.new()
var fresh_save: bool = true

func _enter_tree() -> void:
	_load()

func _exit_tree() -> void:
	save()

func _load() -> void:
	server_save = ServerSave.new()
	client_save = ClientSave.new()

	if OS.has_feature("debug_non_persistent"): return # For testing 2 instances on the same device
	
	if OS.has_feature("dedicated_server"):
		_load_server()
	else:
		_load_client()

func _load_server() -> void:
	var res: Variant = _load_from(SERVER_SAVE_PATH, "ServerSave")
	if res != null:
		server_save = res
		fresh_save = false
		Log.info("Loaded previous save file as [SERVER]")
	else:
		Log.info("Fresh save file as [SERVER]")

func _load_client() -> void:
	var res: Variant = _load_from(CLIENT_SAVE_PATH, "ClientSave")
	if res != null:
		client_save = res
		fresh_save = false
		print(res.username)
		Log.info("Loaded previous save file as [CLIENT]. Playing as %s" % client_save.username)
	else:
		Log.info("Fresh save file as [CLIENT]")

func save() -> void:
	if OS.has_feature("debug_non_persistent"): return

	if OS.has_feature("dedicated_server"):
		before_save_server.emit()
		_save_to(SERVER_SAVE_PATH, server_save)
	else:
		before_save_client.emit()
		_save_to(CLIENT_SAVE_PATH, client_save)

func _save_to(path: String, value: Resource) -> void:
	# if ResourceSaver.save(value, path) != OK:
	# 	Log.warn("Unable to save to %s!" % path)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var(value, true)
	else:
		Log.warn("Unable to save to %s!" % path)

func _load_from(path: String, _type: String) -> Variant:
	# if not FileAccess.file_exists(path): return null
	# return ResourceLoader.load(path, type)
	if not FileAccess.file_exists(path): return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	return file.get_var(true)
