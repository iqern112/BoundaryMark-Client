#main
extends Node

var current_scene: Node = null
var ws_manager: Node = preload("res://Scripts/websocket_manager.gd").new()

var player_uid: String = ""
var room_pass: String = ""


func _ready():
	add_child(ws_manager)
	ws_manager.name = "ws_manager"
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	_load_scene("auth_page")


func _on_ws_message_received(data: Dictionary) -> void:
	# สมมติว่าข้อมูล profile จาก server มาแบบ { "type": "profile", "profile": { "uid": "xxxx" } }
	if data.has("type") and data.type == "profile":
		if data.has("profile") and data.profile.has("uid"):
			set_uid(data.profile.uid)

func connect_to_websocket(id_token: String):
	ws_manager.connect_to_websocket(id_token)

func set_uid(uid: String) -> void:
	player_uid = uid
	print("🎯 UID set in main: ", player_uid)

func get_uid() -> String:
	return player_uid

func set_room_pass(password: String) -> void:
	room_pass = password

func get_room_pass() -> String:
	return room_pass

func _load_scene(path_name: String, params: Dictionary = {}):
	if current_scene:
		current_scene.queue_free()
		current_scene = null

	var scene_path := ""
	match path_name:
		"auth_page":
			scene_path = "res://Scenes/auth_page.tscn"
		"lobby":
			scene_path = "res://Scenes/lobby.tscn"
		"room":
			scene_path = "res://Scenes/room.tscn"
		"game_room":
			scene_path = "res://Scenes/game_room.tscn"
		_:
			push_error("Unknown scene name: %s" % path_name)
			return

	var new_scene = load(scene_path).instantiate()
	new_scene.set_meta("params", params)
	$scene_holder.add_child(new_scene)
	new_scene.name = path_name
	current_scene = new_scene

func _exit_tree():
	ws_manager.disconnect_from_websocket()


func _on_setting_buttom_pressed() -> void:
	$CanvasLayer/blur_backgound.visible = true
	$CanvasLayer/setting_buttom.visible = false

func _on_back_pressed() -> void:
	$CanvasLayer/blur_backgound.visible = false
	$CanvasLayer/setting_buttom.visible = true
