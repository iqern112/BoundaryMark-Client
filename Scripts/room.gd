# room.gd
extends Node2D

@onready var player_list_container: VBoxContainer = $player_inroom/VBoxContainer
@onready var start_button: Button = $start_button
@onready var chat_input: TextEdit = $TabContainer/TabBar/chat_input
@onready var chat_display: RichTextLabel = $TabContainer/TabBar/chat_display
@onready var send_chat_button: Button = $TabContainer/TabBar/send_chat
var room_id: String = ""
var is_ready: bool = false

func _ready():
	if not is_instance_valid(player_list_container):
		print("❌ Error: player_list_container is null")
		return
	if not is_instance_valid(start_button):
		print("❌ Error: start_button is null")
		return
	if not is_instance_valid(chat_input):
		print("❌ Error: chat_input is null")
		return
	if not is_instance_valid(chat_display):
		print("❌ Error: chat_display is null")
		return
	if not is_instance_valid(send_chat_button):
		print("❌ Error: send_chat_button is null")
		return
	var ws_manager = get_node("/root/main/ws_manager")
	if not is_instance_valid(ws_manager):
		print("❌ Error: ws_manager is null")
		return
	if not ws_manager.ws_message_received.is_connected(_on_ws_message_received):
		ws_manager.ws_message_received.connect(_on_ws_message_received)
	room_id = get_meta("params").room_id if has_meta("params") else ""
	if room_id.is_empty():
		print("❌ Error: room_id is empty")
	else:
		print("✅ Room initialized: room_id=%s" % room_id)

func _on_ws_message_received(data: Dictionary):
	print("📥 Received message: %s" % data)
	match data.type:
		"error":
			print("❌ Error: %s" % data.error)
		"room-joined":
			print("✅ Joined room: room_id=%s" % data.room_id)
			room_id = data.room_id
		"room-state":
			print("📥 Room state: room_id=%s, players=%s, ready=%s" % [data.room_id, data.players, data.ready])
			update_player_list(data)
			if data.state == "playing" && all_players_ready(data.ready):
				print("✅ All players ready, loading game_room")
				get_node("/root/main")._load_scene("game_room", {"room_id": room_id})
		"chat":
			if is_instance_valid(chat_display):
				print("📥 Chat message: sender=%s, username=%s, message=%s" % [data.sender, data.get("username", "Unknown"), data.message])
				display_chat_message(data)
			else:
				print("❌ Error: chat_display is null when receiving chat")

func update_player_list(room_state: Dictionary):
	if not is_instance_valid(player_list_container):
		print("❌ Error: player_list_container is null in update_player_list")
		return
	
	for child in player_list_container.get_children():
		child.queue_free()
	
	for player in room_state.players:
		var label = Label.new()
		var username = player.username if player.has("username") else "Unknown"
		var uid = player.uid if player.has("uid") else ""
		var ready_status = "Ready" if room_state.ready.get(uid, false) else "Not Ready"
		label.text = "Player: %s | Status: %s" % [username, ready_status]
		player_list_container.add_child(label)
		print("✅ Updated player: uid=%s, username=%s, status=%s" % [uid, username, ready_status])

func all_players_ready(ready_status: Dictionary) -> bool:
	for player in ready_status:
		if !ready_status[player]:
			return false
	return ready_status.size() >= 2

func display_chat_message(chat_data: Dictionary):
	if not is_instance_valid(chat_display):
		print("❌ Error: chat_display is null in display_chat_message")
		return
	var sender = chat_data.get("username", chat_data.sender)
	var message = chat_data.message
	var time = Time.get_time_string_from_unix_time(chat_data.timestamp / 1000)
	chat_display.append_text("[color=gray][%s][/color] [color=blue]%s[/color]: %s\n" % [time, sender, message])
	chat_display.scroll_to_line(chat_display.get_line_count() - 1)
	print("✅ Displayed chat: %s: %s" % [sender, message])

func _on_start_button_pressed():
	is_ready = !is_ready
	start_button.text = "Ready..." if is_ready else "Start Game!"
	var ws_manager = get_node("/root/main/ws_manager")
	var message = {"room_id": room_id, "ready": is_ready}
	print("📤 Sending mark-ready: %s" % message)
	ws_manager.send_message("mark-ready", message)

func _on_leave_room_pressed():
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("leave-room", {"room_id": room_id})
	await get_tree().create_timer(0.3).timeout # รอ ทำให้เมื่อออกจากล็อบบี้แล้วมันไม่เกิดการโหลดห้องไม่ทัน
	get_node("/root/main")._load_scene("lobby")
	start_button.text = "Start Game!"
	is_ready = false
	if is_instance_valid(chat_display):
		chat_display.clear()
	else:
		print("❌ Error: chat_display is null when clearing")

func _on_send_chat_pressed():
	var message = chat_input.text.strip_edges()
	if message.is_empty() || message.length() > 200:
		print("❌ Invalid chat message")
		return
	var ws_manager = get_node("/root/main/ws_manager")
	var chat_message = {
		"room_id": room_id,
		"message": message
	}
	print("📤 Sending chat: %s" % chat_message)
	ws_manager.send_message("chat", chat_message)
	chat_input.text = ""
