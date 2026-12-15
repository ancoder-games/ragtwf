extends Node

@onready var character_create: CharacterCreate = %CharacterCreate
@onready var connecting: Control = %Connecting

func _ready() -> void:
    if OS.has_feature("dedicated_server"):
        Network.start_server()
    else:
        await character_create.prompt_async()
        connecting.show()
        Network.start_client(_get_server_url())

func _get_server_url() -> String:
    const RELEASE_URL: String = "%d" % Network.PORT
    const DEBUG_URL: String = "ws://localhost:%d" % Network.PORT
    return RELEASE_URL if not OS.is_debug_build() else DEBUG_URL