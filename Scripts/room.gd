#room.gd
extends Node2D

@onready var room_label: Label = $RoomInfo/RoomLabel
@onready var mode_label: Label = $RoomInfo/ModeLabel
@onready var player_count_label: Label = $RoomInfo/PlayerCountLabel
@onready var player_list_container: VBoxContainer = $PlayerListContainer
@onready var my_username_label: Label = $MyPlayerPanel/VBoxContainer/UsernameLabel
@onready var my_title_label: Label = $MyPlayerPanel/VBoxContainer/TitleLabel
@onready var my_status_label: Label = $MyPlayerPanel/VBoxContainer/StatusLabel
@onready var my_position_label: Label = $MyPlayerPanel/VBoxContainer/PositionLabel
@onready var max_players_option: OptionButton = $TabContainer/Settings/VBoxContainer/MaxPlayersOption
@onready var mode_option: OptionButton = $TabContainer/Settings/VBoxContainer/ModeOption
@onready var status_option: OptionButton = $TabContainer/Settings/VBoxContainer/StatusOption
@onready var apply_settings_button: Button = $TabContainer/Settings/VBoxContainer/HBoxContainer/apply_settings_button
@onready var cancel_setting_button: Button = $TabContainer/Settings/VBoxContainer/HBoxContainer/cancel_settings_button
@onready var chat_input: TextEdit = $TabContainer/Chat/VBoxContainer/HBoxContainer/chat_input
@onready var chat_display: RichTextLabel = $TabContainer/Chat/VBoxContainer/chat_display
@onready var send_chat_button: Button = $TabContainer/Chat/VBoxContainer/HBoxContainer/send_chat
@onready var ready_button: Button = $start_button
@onready var leave_button: Button = $leave_room
@onready var password_input: LineEdit = $TabContainer/Settings/VBoxContainer/password_input
@onready var RoomStatusLabel: Label = $RoomInfo/RoomStatusLabel
@onready var toggle_password_visibility_button: Button = $TabContainer/Settings/VBoxContainer/HBoxContainer/toggle_password
@onready var noautoclose_popup = get_node("/root/main/noautoclose_popup")
@onready var autoclose_popup = get_node("/root/main/autoclose_popup")
@onready var leader_popup: PopupPanel = $LeaderPopup
@onready var main_node = get_node("/root/main")


var room_id: String = ""
var is_ready: bool = false
var my_uid: String = "" # ตั้งค่าจาก ws_manager หรือ auth
var leader_options = ["Emperor Caesar", "Qin Shi Huang", "King Ashoka", "King Ramesses"]
var player_template = preload("res://scenes/player_template.tscn") # PanelContainer กับ UsernameLabel, TitleLabel, StatusLabel, AvatarTextureButton
var password_visible: bool = false
var current_password: String = ""
var original_max_players: int = 0
var original_mode: String = "Repeatable leaders"
var original_status: String = "Public"
var my_leader_avatar: String = ""  # ตัวแปรเก็บ leader ปัจจุบันของผู้เล่น


func _ready():
	my_uid = main_node.get_uid()
	print("🏷 Lobby loaded, my UID:", my_uid)
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	ready_button.connect("pressed", _on_ready_pressed)
	leave_button.connect("pressed", _on_leave_room_pressed)
	send_chat_button.connect("pressed", _on_send_chat_pressed)
	apply_settings_button.connect("pressed", _on_apply_settings_pressed)
	cancel_setting_button.connect("pressed", _on_cancel_settings_pressed)
	# ตั้งค่า OptionButton
	max_players_option.add_item("2")
	max_players_option.add_item("3")
	max_players_option.add_item("4")
	mode_option.add_item("Repeatable leaders")
	mode_option.add_item("Random leader")
	mode_option.add_item("Unique leader")
	status_option.add_item("Public")
	status_option.add_item("Private")
	status_option.connect("item_selected", Callable(self, "_on_status_option_changed"))
	toggle_password_visibility_button.connect("pressed", Callable(self, "_on_toggle_password_visibility_pressed"))
	password_input.secret = true  # เริ่มต้นซ่อนรหัส
	toggle_password_visibility_button.text = "👁️"  # หรือใช้ icon ตามใจชอบ


	# ตั้งค่า TabContainer ให้เลือกแท็บ Chat เป็นค่าเริ่มต้น
	var tab_container = $TabContainer
	tab_container.current_tab = 0 # แท็บ Chat

func _on_status_option_changed(index: int) -> void:
	var selected_status = status_option.get_item_text(index)
	password_input.visible = (selected_status == "Private")
	toggle_password_visibility_button.visible = password_input.visible

func _on_toggle_password_visibility_pressed():
	password_visible = !password_visible
	password_input.secret = not password_visible
	# เปลี่ยนไอคอนปุ่มตามสถานะ
	toggle_password_visibility_button.text = "👁️" if not password_visible else "🙈"

func _on_ws_message_received(data: Dictionary):
	match data.type:
		"room-state":
			print("📥 [DEBUG] Received room-state:", data)
			# ถ้าเราไม่อยู่ใน players ของห้องแล้ว ให้กลับไป lobby เลย
			if typeof(data.players) == TYPE_DICTIONARY:
				if not data.players.has(my_uid):
					print("🚪 You are no longer in this room. Returning to lobby.")
					autoclose_popup.show_error_autoclose("คุณถูกลบออกจากห้อง")
					get_node("/root/main")._load_scene("lobby")
					return
			elif typeof(data.players) == TYPE_ARRAY:
				var still_here = false
				for p in data.players:
					if p.uid == my_uid:
						still_here = true
						break
				if not still_here:
					print("🚪 You are no longer in this room. Returning to lobby.")
					autoclose_popup.show_error_autoclose("คุณถูกลบออกจากห้อง")
					get_node("/root/main")._load_scene("lobby")
					return
			update_room_ui(data)

		"lobby-joined":
			print("🚪 [DEBUG] Received lobby-joined:", data)
			if data.reason:
				autoclose_popup.show_error_autoclose(data.reason)
			# เคลียร์ค่า room_id, is_ready และ UI
			room_id = ""
			is_ready = false
			get_node("/root/main")._load_scene("lobby")
		"chat":
			display_chat_message(data)
		"error":
			noautoclose_popup.show_error(data.error)
		"to-game":
			print("🎮 Switching to game room...")
			#clear_room_ui()
			main_node._load_scene("game", {"room_id": room_id})

#func clear_room_ui():
	## เคลียร์ avatar list
	#for child in avatars_container.get_children():
		#child.queue_free()
	#
	## เคลียร์ชื่อผู้เล่น / ปุ่ม
	#player_name_label.text = ""
	#ready_button.disabled = false
	#ready_button.text = "พร้อม"
	#
	## รีเซตค่าภายใน
	#room_id = ""
	#players.clear()
	#ready_states.clear()


func update_room_ui(room_state: Dictionary):
	# อัปเดต original_* จาก server state ก่อน
	original_max_players = int(room_state.get("max_players", 2))
	original_mode = str(room_state.get("mode", "Repeatable leaders"))
	original_status = str(room_state.get("status", "Public"))
	
	room_id = str(room_state["room_id"])
	room_label.text = "Room: " + room_id
	mode_label.text = "Mode: " + str(room_state["mode"])
	player_count_label.text = "Player Number: " + str(room_state["players"].size()) + "/" + str(int(room_state["max_players"]))
	RoomStatusLabel.text = "Status: " + str(room_state["status"])
	
	var max_players_index = get_item_index_by_text(max_players_option, str(original_max_players).strip_edges())
	max_players_option.select(max_players_index)
	max_players_option.queue_redraw() # บังคับรีเฟรช UI
	var mode_index = get_item_index_by_text(mode_option, original_mode.strip_edges())
	mode_option.select(mode_index)
	mode_option.queue_redraw()
	var status_index = get_item_index_by_text(status_option, original_status.strip_edges())
	status_option.select(status_index)
	status_option.queue_redraw()

	password_input.visible = (status_option.text == "Private")
	if password_input.visible:
		# ถ้า server ส่ง password ที่ไม่ว่าง ให้เก็บและแสดง
		if room_state.has("password") and room_state["password"] != "":
			current_password = room_state["password"]
		else:
			main_node = get_node("/root/main")
			password_input.text = main_node.get_room_pass()
			current_password = main_node.get_room_pass()
	else:
		# ถ้าไม่ใช่ private ให้เคลียร์
		current_password = ""
	
	password_input.text = current_password

	# แปลง players เป็น array ตามชนิดข้อมูลที่ได้รับ
	print(typeof(room_state["players"]))  # 17 = Dictionary, 18 = Array
	print(room_state["players"])
	var players_array = []
	if typeof(room_state["players"]) == TYPE_DICTIONARY:
		for key in room_state["players"].keys():
			var player_data = room_state["players"][key]
			player_data["uid"] = key  # เก็บ uid จาก key
			players_array.append(player_data)
	elif typeof(room_state["players"]) == TYPE_ARRAY:
		players_array = room_state["players"]
	else:
		print("Error: room_state.players is neither Dictionary nor Array")
		return

	# หาผู้เล่นตัวเอง
	#var filtered_players = players_array.filter(func(p): return p["uid"] == my_uid)
	var filtered_players = players_array.filter(func(p):
		return typeof(p) == TYPE_DICTIONARY and p.has("uid") and p["uid"] == my_uid)
	var my_player = null
	if filtered_players.size() > 0:
		my_player = filtered_players[0]

	if my_player != null:
		my_username_label.text = "ผู้เล่น: " + my_player["username"]
		my_title_label.text = "ฉายา: " + my_player["title"]
		my_status_label.text = "สถานะ: " + ("พร้อม" if is_ready else "ไม่พร้อม")
		my_position_label.text = "ตำแหน่ง: " + ("เจ้าของห้อง" if room_state["owner_uid"] == my_uid else "ไม่ใช่เจ้าของห้อง")
	else:
		my_username_label.text = "ผู้เล่น: ไม่พบข้อมูล"
		my_title_label.text = ""
		my_status_label.text = ""
		my_position_label.text = ""

	# แสดง/ซ่อนส่วนควบคุมการตั้งค่าสำหรับเจ้าของห้อง
	var settings_container = $TabContainer/Settings/VBoxContainer
	settings_container.visible = room_state["owner_uid"] == my_uid

	# ล้างรายชื่อผู้เล่นเดิม
	for child in player_list_container.get_children():
		child.queue_free()

	# เพิ่มผู้เล่นใหม่ลง UI
	for player in players_array:
		var player_instance = player_template.instantiate()
		player_instance.get_node("HBoxContainer/Panel/VBoxContainer/UsernameLabel").text = "ผู้เล่น: " + player["username"]
		player_instance.get_node("HBoxContainer/Panel/VBoxContainer/HBoxContainer/TitleLabel").text = "ฉายา: " + player["title"]
		player_instance.get_node("HBoxContainer/Panel/VBoxContainer/HBoxContainer/StatusLabel").text = "สถานะ: " + ("พร้อม" if room_state["ready"][player["uid"]] else "ไม่พร้อม")

		var avatar_path = "res://asset/" + player["leader_avatar"] + ".png" if player["leader_avatar"] != "" else "res://asset/question_mark.png"
		player_instance.get_node("HBoxContainer/AvatarTextureButton").texture_normal = load(avatar_path)
		if player["leader_avatar"] != "":
			if player["uid"] == my_uid:
				my_leader_avatar = player["leader_avatar"]
		#if player["uid"] == my_uid and room_state["mode"] != "Random leader":
			#player_instance.get_node("HBoxContainer/AvatarTextureButton").connect("pressed", _on_avatar_pressed.bind(room_state["mode"], players_array))
		var btn = player_instance.get_node("HBoxContainer/AvatarTextureButton")
		if player["uid"] == my_uid and room_state["mode"] != "Random leader":
			if player["leader_avatar"] == "":
				btn.texture_normal = preload("res://asset/select_your_leader.png")
			btn.connect("pressed", _on_avatar_pressed.bind(room_state["mode"], players_array))

		player_list_container.add_child(player_instance)


# ฟังก์ชันช่วยเหลือเพื่อค้นหาดัชนีของไอเทมใน OptionButton จากข้อความ
func get_item_index_by_text(option_button: OptionButton, text: String) -> int:
	for i in range(option_button.get_item_count()):
		if option_button.get_item_text(i) == text:
			return i
	return 0  # คืนค่า 0 ถ้าไม่พบ (ค่าเริ่มต้น)

func _on_cancel_settings_pressed():
	var max_players_index = get_item_index_by_text(max_players_option, str(original_max_players).strip_edges())
	max_players_option.select(max_players_index)
	max_players_option.queue_redraw()
	var mode_index = get_item_index_by_text(mode_option, original_mode.strip_edges())
	mode_option.select(mode_index)
	mode_option.queue_redraw()
	var status_index = get_item_index_by_text(status_option, original_status.strip_edges())
	status_option.select(status_index)
	status_option.queue_redraw()
	
	_on_status_option_changed(status_index)
	
	if original_status == "Private":
		# คืนค่ารหัสผ่านเดิมกลับไปที่ input
		password_input.text = current_password
	else:
		password_input.text = ""
		current_password = ""

func _on_avatar_pressed(mode: String, all_players: Array):
	var buttons = [
		$LeaderPopup/VBoxContainer/HBoxContainer/leader1,  # leader1
		$LeaderPopup/VBoxContainer/HBoxContainer/leader2, # leader2
		$LeaderPopup/VBoxContainer/HBoxContainer2/leader3, # leader3
		$LeaderPopup/VBoxContainer/HBoxContainer2/leader4 # leader4
	]
	for i in range(leader_options.size()):
		var leader = leader_options[i]
		var button = buttons[i]
		button.texture_normal = load("res://asset/" + leader + ".png")
		button.disabled = false
		if mode == "Unique leader":
			for p in all_players:
				if p.leader_avatar == leader and p.uid != my_uid:
					button.disabled = true
					break
		# ลบการเชื่อมต่อสัญญาณเก่าทั้งหมด
		if button.is_connected("pressed", _on_leader_selected):
			button.disconnect("pressed", _on_leader_selected)
		# เชื่อมต่อสัญญาณใหม่
		button.connect("pressed", _on_leader_selected.bind(leader))
	
	# แสดง LeaderPopup
	leader_popup.popup_centered()

func _on_leader_selected(new_leader: String):
	my_leader_avatar = new_leader   # เก็บไว้ client-side
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("change-leader", {"room_id": room_id, "new_leader": new_leader})
	leader_popup.hide()



func _on_apply_settings_pressed():
	var new_max = int(max_players_option.text)
	var new_mode = mode_option.text
	var new_status = status_option.text
	var ws_manager = get_node("/root/main/ws_manager")

	var update_data = {
		"room_id": room_id,
		"max_players": new_max,
		"mode": new_mode,
		"status": new_status,
	}

	if new_status == "Private":
		var pw = password_input.text.strip_edges()
		if pw.length() >= 4:
			update_data["password"] = pw
			main_node.set_room_pass(pw)
			#current_password = pw  # เก็บรหัสนี้ไว้เลย
		else:
			print("❌ รหัสผ่านต้องมีความยาวอย่างน้อย 4 ตัวอักษร")
			return

	ws_manager.send_message("update-room-settings", update_data)

	# อัพเดต original ค่าปัจจุบัน
	original_max_players = new_max
	original_mode = new_mode
	original_status = new_status



func _on_ready_pressed():
	is_ready = !is_ready
	
	if is_ready and original_mode != "Random leader":
		if my_leader_avatar == "":
			is_ready = false
			autoclose_popup.show_error_autoclose("กรุณาเลือก leader ก่อน")
			return
	
	ready_button.text = "พร้อม" if is_ready else "ไม่พร้อม"
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("mark-ready", {"room_id": room_id, "ready": is_ready})


func _on_leave_room_pressed():
	my_leader_avatar = ""
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("leave-room", {"room_id": room_id})
	get_node("/root/main")._load_scene("lobby")

func _on_send_chat_pressed():
	var message = chat_input.text.strip_edges()
	if message.is_empty() || message.length() > 200:
		print("❌ Invalid chat message")
		return
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("chat", {"room_id": room_id, "message": message})
	chat_input.text = ""

func display_chat_message(chat_data: Dictionary):
	var sender = chat_data.get("username", chat_data.sender)
	var message = chat_data.message
	var time = Time.get_time_string_from_unix_time(chat_data.timestamp / 1000)
	chat_display.append_text("[color=white][%s][/color] [color=blue]%s[/color]: %s\n" % [time, sender, message])
	chat_display.scroll_to_line(chat_display.get_line_count() - 1)


func _on_war_pressed() -> void:
	$war_animation.visible = true
	$war_animation.play("war_time")
	$war_animation/war_music.play()
	await $war_animation.animation_finished
	$war_animation.visible = false
