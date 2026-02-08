extends Node

var current_scene: Node = null
var ws_manager: Node = preload("res://scripts/websocket_manager.gd").new()

var player_uid: String = ""
var room_pass: String = ""

@onready var autoclose_popup = $autoclose_popup
@onready var noautoclose_popup = $noautoclose_popup

func _ready():
	add_child(ws_manager)
	ws_manager.name = "ws_manager"
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	_load_scene("auth")  # => res://Scenes/auth_page.tscn

func _on_ws_message_received(data: Dictionary) -> void:
	if data.has("type") and data.type == "profile":
		if data.has("profile") and data.profile.has("uid"):
			set_uid(data.profile.uid)

func connect_to_websocket(id_token: String):
	#if ws_manager.ws_connected.is_connected(_on_ws_connected):
		#ws_manager.ws_connected.disconnect(_on_ws_connected)
	#if ws_manager.ws_error.is_connected(_on_ws_error):
		#ws_manager.ws_error.disconnect(_on_ws_error)
	ws_manager.connect_to_websocket(id_token)

func _on_ws_connected() -> void:
	_load_scene("lobby")

func _on_ws_error(error: String) -> void:
	if is_instance_valid(noautoclose_popup):
		noautoclose_popup.show_error("❌ WebSocket connection failed: %s" % error)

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
		"auth":     scene_path = "res://scenes/auth_page.tscn"
		"login":    scene_path = "res://scenes/login_page.tscn"
		"register": scene_path = "res://scenes/register_page.tscn"
		"lobby":    scene_path = "res://scenes/lobby.tscn"
		"room":     scene_path = "res://scenes/room.tscn"
		"game":     scene_path = "res://scenes/game.tscn"
		_:          push_error("Unknown scene name: %s" % path_name); return

	var new_scene = load(scene_path).instantiate()
	new_scene.set_meta("params", params)
	$scene_holder.add_child(new_scene)
	new_scene.name = path_name
	current_scene = new_scene


func _exit_tree():
	ws_manager.disconnect_from_websocket()


# ปุ่ม UI (ถ้ามี)
func _on_setting_buttom_pressed() -> void:
	$CanvasLayer/blur_backgound.visible = true
	$CanvasLayer/setting_buttom.visible = false
	$game_info/g_info.visible = false

func _on_back_pressed() -> void:
	$CanvasLayer/blur_backgound.visible = false
	$CanvasLayer/setting_buttom.visible = true
	$game_info/g_info.visible = true


func _on_g_info_pressed() -> void:
	$game_info/g_inforoot.visible = true
	$game_info/g_info.visible = false
	$CanvasLayer/setting_buttom.visible = false



func _on_info_allclose_pressed() -> void:
	$game_info/g_inforoot.visible = false
	$game_info/g_info.visible = true
	$CanvasLayer/setting_buttom.visible = true
	var sc := $game_info/g_inforoot.get_node_or_null("ScrollContainer") 
	if sc:
		sc.scroll_vertical = 0
		sc.scroll_horizontal = 0
