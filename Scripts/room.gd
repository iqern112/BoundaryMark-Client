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
@onready var chat_input: TextEdit = $TabContainer/Chat/VBoxContainer/HBoxContainer/chat_input
@onready var chat_display: RichTextLabel = $TabContainer/Chat/VBoxContainer/chat_display
@onready var send_chat_button: Button = $TabContainer/Chat/VBoxContainer/HBoxContainer/send_chat
@onready var ready_button: Button = $start_button
@onready var leave_button: Button = $leave_room
@onready var noautoclose_popup = get_node("/root/main/noautoclose_popup")
@onready var autoclose_popup = get_node("/root/main/autoclose_popup")
@onready var leader_popup: PopupPanel = $LeaderPopup
@onready var main_node = get_node("/root/main")


var room_id: String = ""
var is_ready: bool = false
var my_uid: String = "" # ตั้งค่าจาก ws_manager หรือ auth
var leader_options = ["leader1", "leader2", "leader3", "leader4"]
var player_template = preload("res://scenes/player_template.tscn") # PanelContainer กับ UsernameLabel, TitleLabel, StatusLabel, AvatarTextureButton

func _ready():
	my_uid = main_node.get_uid()
	print("🏷 Lobby loaded, my UID:", my_uid)
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	ready_button.connect("pressed", _on_ready_pressed)
	leave_button.connect("pressed", _on_leave_room_pressed)
	send_chat_button.connect("pressed", _on_send_chat_pressed)
	apply_settings_button.connect("pressed", _on_apply_settings_pressed)
	
	# ตั้งค่า OptionButton
	max_players_option.add_item("2")
	max_players_option.add_item("3")
	max_players_option.add_item("4")
	mode_option.add_item("Repeatable leaders")
	mode_option.add_item("Random leader")
	mode_option.add_item("Unique leader")
	status_option.add_item("Public")
	status_option.add_item("Private")
	
	# ตั้งค่า TabContainer ให้เลือกแท็บ Chat เป็นค่าเริ่มต้น
	var tab_container = $TabContainer
	tab_container.current_tab = 0 # แท็บ Chat


func _on_ws_message_received(data: Dictionary):
	match data.type:
		"room-state":
			update_room_ui(data)
		"lobby-joined":
			if data.reason:
				autoclose_popup.show_error_autoclose(data.reason)
			get_node("/root/main")._load_scene("lobby")
		"chat":
			display_chat_message(data)
		"error":
			noautoclose_popup.show_error(data.error)

func update_room_ui(room_state: Dictionary):
	print("55555555555")
	print(my_uid)
	room_id = room_state["room_id"]
	room_label.text = "Room: " + str(room_state["room_id"])
	mode_label.text = "Mode: " + str(room_state["mode"])
	player_count_label.text = "จำนวน: " + str(room_state["players"].size()) + "/" + str(room_state["max_players"])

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
	var filtered_players = players_array.filter(func(p): return p["uid"] == my_uid)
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

		if player["uid"] == my_uid and room_state["mode"] != "Random leader":
			player_instance.get_node("HBoxContainer/AvatarTextureButton").connect("pressed", _on_avatar_pressed.bind(room_state["mode"], players_array))

		player_list_container.add_child(player_instance)


#func update_room_ui(room_state: Dictionary):
	#room_id = room_state.room_id
	#room_label.text = "Room: " + room_state.room_id
	#mode_label.text = "Mode: " + room_state.mode
	#player_count_label.text = "จำนวน: " + str(room_state.players.size()) + "/" + str(room_state.max_players)
	#
	## แปลง players เป็น array ตามชนิดข้อมูลที่ได้รับ
	#print(typeof(room_state.players))  # 17 = Dictionary, 18 = Array
	#print(room_state.players)
	#var players_array = []
	#if typeof(room_state.players) == TYPE_DICTIONARY:
		#for key in room_state.players.keys():
			#players_array.append(room_state.players[key])
	#elif typeof(room_state.players) == TYPE_ARRAY:
		#players_array = room_state.players
	#else:
		#print("Error: room_state.players is neither Dictionary nor Array")
		#return
	#
	## หาผู้เล่นตัวเอง
	#var filtered_players = players_array.filter(func(p): return p.uid == my_uid)
#
	#var my_player = null
	#if filtered_players.size() > 0:
		#my_player = filtered_players[0]
	#else:
		#my_player = null
	#
	#if my_player != null:
		#my_username_label.text = "ผู้เล่น: " + my_player.username
		#my_title_label.text = "ฉายา: " + my_player.title
		#my_status_label.text = "สถานะ: " + ("พร้อม" if is_ready else "ไม่พร้อม")
		#my_position_label.text = "ตำแหน่ง: " + ("เจ้าของห้อง" if room_state.owner_uid == my_uid else "ไม่ใช่เจ้าของห้อง")
	#else:
		#my_username_label.text = "ผู้เล่น: ไม่พบข้อมูล"
		#my_title_label.text = ""
		#my_status_label.text = ""
		#my_position_label.text = ""
#
	## แสดง/ซ่อนส่วนควบคุมการตั้งค่าสำหรับเจ้าของห้อง
	#var settings_container = $TabContainer/Settings/VBoxContainer
	#settings_container.visible = room_state.owner_uid == my_uid
#
	## รายชื่อผู้เล่น
	#for child in player_list_container.get_children():
		#child.queue_free()
	#for player in players_array:
		#var player_instance = player_template.instantiate()
		#player_instance.get_node("HBoxContainer/Panel/VBoxContainer/UsernameLabel").text = "ผู้เล่น: " + player.username
		#player_instance.get_node("HBoxContainer/Panel/VBoxContainer/HBoxContainer/TitleLabel").text = "ฉายา: " + player.title
		#player_instance.get_node("HBoxContainer/Panel/VBoxContainer/HBoxContainer/StatusLabel").text = "สถานะ: " + ("พร้อม" if room_state.ready[player.uid] else "ไม่พร้อม")
		#var avatar_path = "res://assets/leaders/" + player.leader_avatar + ".png" if player.leader_avatar != "" else "res://asset/question_mark.png"
		#player_instance.get_node("HBoxContainer/AvatarTextureButton").texture_normal = load(avatar_path)
		#if player.uid == my_uid and room_state.mode != "Random leader":
			#player_instance.get_node("HBoxContainer/AvatarTextureButton").connect("pressed", _on_avatar_pressed.bind(room_state.mode, players_array))
		#player_list_container.add_child(player_instance)


func _on_avatar_pressed(mode: String, all_players: Array):
	var buttons = [
		$LeaderPopup/VBoxContainer/HBoxContainer/leader1,  # leader1
		$LeaderPopup/VBoxContainer/HBoxContainer/leader2, # leader2
		$LeaderPopup/VBoxContainer/HBoxContainer2/leader3, # leader3
		$LeaderPopup/VBoxContainer/HBoxContainer2/leader4 # leader4
	]
	
	# อัปเดต TextureButton ตาม leader_options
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
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("change-leader", {"room_id": room_id, "new_leader": new_leader})
	leader_popup.hide()

func _on_apply_settings_pressed():
	var new_max = int(max_players_option.text)
	var new_mode = mode_option.text
	var new_status = status_option.text
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("update-room-settings", {"room_id": room_id, "max_players": new_max, "mode": new_mode, "status": new_status})

func _on_ready_pressed():
	is_ready = !is_ready
	ready_button.text = "พร้อม" if is_ready else "ไม่พร้อม"
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("mark-ready", {"room_id": room_id, "ready": is_ready})

func _on_leave_room_pressed():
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
	chat_display.append_text("[color=red][%s][/color] [color=blue]%s[/color]: %s\n" % [time, sender, message])
	chat_display.scroll_to_line(chat_display.get_line_count() - 1)
