#lobby
extends Node2D

@onready var option_button: OptionButton = $PopupPanel/VBoxContainer/OptionButton
@onready var room_list_container: VBoxContainer = $Control/room_list/VBoxContainer

var max_player_in_room: int = 2
var my_room_id: String = ""
var my_uid: String = ""

func _ready() -> void:
	if not is_instance_valid(option_button):
		print("❌ Error: option_button is null")
		return
	if not is_instance_valid(room_list_container):
		print("❌ Error: room_list_container is null")
		return
	option_button.add_item("max 2 player")
	option_button.add_item("max 3 player")
	option_button.add_item("max 4 player")
	option_button.select(0)
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.ws_message_received.connect(_on_ws_message_received)

func _on_ws_message_received(data: Dictionary):
	match data.type:
		"error":
			print("❌ Error: %s" % data.error)
		"lobby-state":
			update_room_list(data)
		"room-created":
			my_room_id = data.room_id
			print("✅ Room created: %s" % my_room_id)
			$PopupPanel.hide()  # ซ่อน PopupPanel เมื่อสร้างห้องสำเร็จ
			get_node("/root/main")._load_scene("room", {"room_id": my_room_id})
		"room-joined":
			my_room_id = data.room_id
			print("✅ Joined room: %s" % my_room_id)
			get_node("/root/main")._load_scene("room", {"room_id": my_room_id})

func update_room_list(lobby_state: Dictionary):
	if not is_instance_valid(room_list_container):
		print("❌ Error: room_list_container is null in update_room_list")
		return
	for child in room_list_container.get_children():
		child.queue_free()
	
	for room in lobby_state.rooms:
		var button = Button.new()
		button.text = "Room: %s | Players: %d/%d" % [room.room_id, room.players, room.max_players]
		button.connect("pressed", Callable(self, "_on_room_button_pressed").bind(room.room_id))
		room_list_container.add_child(button)

func _on_create_room_pressed() -> void:
	$PopupPanel.popup()

func _on_option_button_item_selected(index: int) -> void:
	match index:
		0:
			max_player_in_room = 2
		1:
			max_player_in_room = 3
		2:
			max_player_in_room = 4

func _on_create_pressed():
	var ws_manager = get_node("/root/main/ws_manager")
	var message = {
		"max_players": max_player_in_room
	}
	print("📤 Sending create-room: %s" % message)
	ws_manager.send_message("create-room", message)

func _on_room_button_pressed(room_id: String):
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("join-room", {"room_id": room_id})
