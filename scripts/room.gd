#room.gd
extends Control

@onready var room_label: Label = $RoomInfo/RoomLabel
@onready var mode_label: Label = $RoomInfo/ModeLabel
@onready var player_count_label: Label = $RoomInfo/PlayerCountLabel
@onready var player_list_container: VBoxContainer = $PlayerListContainer
@onready var my_username_label: Label = $MyPlayerPanel/Control/VBoxContainer/UsernameLabel
@onready var my_title_label: Label = $MyPlayerPanel/Control/VBoxContainer/TitleLabel
@onready var my_status_label: Label = $MyPlayerPanel/Control/VBoxContainer/StatusLabel
@onready var my_position_label: Label = $MyPlayerPanel/Control/VBoxContainer/PositionLabel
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
@onready var t_time_opp: OptionButton = $TabContainer/Settings/VBoxContainer/turn_time
@onready var noautoclose_popup = get_node("/root/main/noautoclose_popup")
@onready var autoclose_popup = get_node("/root/main/autoclose_popup")
@onready var leader_popup: PopupPanel = $LeaderPopup
@onready var main_node = get_node("/root/main")

@onready var buttons := [
	$LeaderPopup/Control/leader1,
	$LeaderPopup/Control/leader2,
	$LeaderPopup/Control/leader3,
	$LeaderPopup/Control/leader4
]

const MAX_PLAYER_VALUES = [2, 3, 4]

const MODE_CODES = ["Repeatable", "Random", "Unique"]
const MODE_LABELS = ["เลือกผู้นำซ้ำได้", "สุ่มผู้นำ", "เลือกผู้นำซ้ำไม่ได้"]

const STATUS_CODES = ["Public", "Private"]
const STATUS_LABELS = ["สาธารณะ", "ส่วนตัว"]


var leader_options := [
	"Emperor_Caesar",
	"Qin_Shi_Huang",
	"King_Ashoka",
	"King_Ramesses"
]
var room_id: String = ""
var is_ready: bool = false
var my_uid: String = "" # ตั้งค่าจาก ws_manager หรือ auth
var player_template = preload("res://scenes/player_template.tscn") # PanelContainer กับ UsernameLabel, TitleLabel, StatusLabel, AvatarTextureButton
var password_visible: bool = false
var current_password: String = ""
var original_max_players: int = 0
var original_mode: String = "Repeatable"
var original_status: String = "Public"
var original_t_time: int = 5
var my_leader_avatar: String = ""  # ตัวแปรเก็บ leader ปัจจุบันของผู้เล่น
var turn_time: int = 60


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
	# ตั้งค่า OptionButton ด้วย label ไทย แต่เก็บค่าภายในเป็น code / value

	# Max players
	for i in MAX_PLAYER_VALUES.size():
		var v = MAX_PLAYER_VALUES[i]
		max_players_option.add_item("สูงสุด %d คน" % v, v)
	max_players_option.select(0)

	# Mode (โหมดเกม)
	for i in MODE_CODES.size():
		mode_option.add_item(MODE_LABELS[i], i) # id = index ของ MODE_CODES
	mode_option.select(0)

	# Status (สถานะห้อง)
	for i in STATUS_CODES.size():
		status_option.add_item(STATUS_LABELS[i], i) # id = index ของ STATUS_CODES
	status_option.select(0)

	status_option.connect("item_selected", Callable(self, "_on_status_option_changed"))
	toggle_password_visibility_button.connect("pressed", Callable(self, "_on_toggle_password_visibility_pressed"))
	password_input.secret = true
	toggle_password_visibility_button.text = "👁️"



	# ตั้งค่า TabContainer ให้เลือกแท็บ Chat เป็นค่าเริ่มต้น
	var tab_container = $TabContainer
	tab_container.current_tab = 0 # แท็บ Chat

func get_index_from_code(codes: Array, code: String) -> int:
	var idx := codes.find(code)
	return idx if idx != -1 else 0

func get_index_for_max_players(value: int) -> int:
	for i in range(max_players_option.get_item_count()):
		if max_players_option.get_item_id(i) == value:
			return i
	return 0



func _on_status_option_changed(index: int) -> void:
	var selected_status_code = STATUS_CODES[index]  # "Public" หรือ "Private"
	password_input.visible = (selected_status_code == "Private")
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
					autoclose_popup.show_error_autoclose("You are removed from the room.")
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
					autoclose_popup.show_error_autoclose("You are removed from the room.")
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
	original_mode = str(room_state.get("mode", "Repeatable"))   # code อังกฤษ
	original_status = str(room_state.get("status", "Public"))   # code อังกฤษ
	original_t_time = int(room_state.get("turn_time", 60))
	
	room_id = str(room_state["room_id"])
	room_label.text = room_id

	# --- อ่าน code จาก server (อังกฤษ) ---
	var mode_code: String = str(room_state.get("mode", "Repeatable"))
	var status_code: String = str(room_state.get("status", "Public"))

	# --- แปลงเป็น index แล้วแสดง label ภาษาไทย ---
	var mode_index_for_label := get_index_from_code(MODE_CODES, mode_code)
	var status_index_for_label := get_index_from_code(STATUS_CODES, status_code)

	mode_label.text = MODE_LABELS[mode_index_for_label]          # 🟢 แสดงภาษาไทย
	RoomStatusLabel.text = STATUS_LABELS[status_index_for_label] # 🟢 แสดงภาษาไทย

	player_count_label.text = "%d/%d" % [
		room_state["players"].size(),
		int(room_state["max_players"])
	]
	
	var max_players_index = get_index_for_max_players(original_max_players)
	max_players_option.select(max_players_index)
	max_players_option.queue_redraw()

	var mode_index = get_index_from_code(MODE_CODES, original_mode)
	mode_option.select(mode_index)
	mode_option.queue_redraw()

	var status_index = get_index_from_code(STATUS_CODES, original_status)
	status_option.select(status_index)
	status_option.queue_redraw()

	var t_time = get_item_index_by_text(t_time_opp, str(original_t_time).strip_edges())
	t_time_opp.select(t_time)
	t_time_opp.queue_redraw()

	# ใช้โค้ดสถานะแทนเช็ค text จาก OptionButton
	password_input.visible = (original_status == "Private")
	toggle_password_visibility_button.visible = password_input.visible

	if password_input.visible:
		if room_state.has("password") and room_state["password"] != "":
			current_password = room_state["password"]
		else:
			main_node = get_node("/root/main")
			password_input.text = main_node.get_room_pass()
			current_password = main_node.get_room_pass()
	else:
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
		my_username_label.text = "Name: " + my_player["username"]
		my_title_label.text = "Title: " + my_player["title"]
		my_status_label.text = "Status: " + ("Ready" if is_ready else "Waiting")
		my_position_label.text = "Positon: " + ("Owner" if room_state["owner_uid"] == my_uid else "Guest")
	else:
		my_username_label.text = "Not Found"
		my_title_label.text = ""
		my_status_label.text = ""
		my_position_label.text = ""

	# แสดง/ซ่อนส่วนควบคุมการตั้งค่าสำหรับเจ้าของห้อง
	var settings_container = $TabContainer/Settings/VBoxContainer
	settings_container.visible = room_state["owner_uid"] == my_uid
	var add_bot = $add_bot
	add_bot.visible = room_state["owner_uid"] == my_uid
	if add_bot.pressed.is_connected(_on_add_bot_pressed):
					add_bot.pressed.disconnect(_on_add_bot_pressed)
	if add_bot.pressed.is_connected(_on_random_mode_bot):
					add_bot.pressed.disconnect(_on_random_mode_bot)
	
	if room_state["mode"] == "Random":
		add_bot.pressed.connect(_on_random_mode_bot.bind(room_state["mode"]))
	else:
		add_bot.pressed.connect(_on_add_bot_pressed.bind(room_state["mode"], players_array))
	# ล้างรายชื่อผู้เล่นเดิม
	for child in player_list_container.get_children():
		child.queue_free()

	# เพิ่มผู้เล่นใหม่ลง UI
	for player in players_array:
		var player_instance = player_template.instantiate()
		player_instance.get_node("HBoxContainer/Panel/UsernameLabel").text = player["username"]
		player_instance.get_node("HBoxContainer/Panel/TitleLabel").text = player["title"]
		player_instance.get_node("HBoxContainer/Panel/StatusLabel").text = ("Ready" if room_state["ready"][player["uid"]] else "Waiting")
		var color_path = "res://asset/room_page/" + player["color"] + ".png"
		player_instance.get_node("HBoxContainer/Control/color").texture = load(color_path)
		var avatar_path = "res://asset/room_page/" + player["leader_avatar"] + ".png" if player["leader_avatar"] != "" else "res://asset/room_page/num.png"
		player_instance.get_node("HBoxContainer/Control/leader").texture = load(avatar_path)
		
		if player["uid"] == my_uid:
			$select_leader_info/color.texture = load(color_path)

			var my_leader_path = "res://asset/room_page/" + player["leader_avatar"] + ".png" if player["leader_avatar"] != "" else "res://asset/room_page/num.png"
			var tex: Texture2D = load(my_leader_path)

			var avatar_rect: TextureRect = $avatar          # รูปที่โชว์ leader
			var butt: Button = $select_avatar         # ปุ่มกดเลือก leader

			# ตั้งรูปให้ avatar
			avatar_rect.texture  = tex
			my_leader_avatar = player["leader_avatar"]


			# ✅ ใช้ select_avatar เป็นตัวเปิด popup เลือก leader
			if room_state["mode"] == "Random" or room_state["mode"] == "":
				# โหมด Random ห้ามเลือก leader เอง
				butt.disabled = true
				if butt.pressed.is_connected(_on_avatar_pressed):
					butt.pressed.disconnect(_on_avatar_pressed)
			else:
				butt.disabled = false
				if butt.pressed.is_connected(_on_avatar_pressed):
					butt.pressed.disconnect(_on_avatar_pressed)
				butt.pressed.connect(_on_avatar_pressed.bind(room_state["mode"], players_array, "human"))

				
		if room_state["owner_uid"] == my_uid:
			if player["title"] == "bot":
				var kick = player_instance.get_node("HBoxContainer/Panel/kick")
				kick.visible = true
				
				kick.pressed.connect(_on_kick_bot_pressed.bind(player["uid"]))

		player_list_container.add_child(player_instance)


# ฟังก์ชันช่วยเหลือเพื่อค้นหาดัชนีของไอเทมใน OptionButton จากข้อความ
func get_item_index_by_text(option_button: OptionButton, text: String) -> int:
	for i in range(option_button.get_item_count()):
		if option_button.get_item_text(i) == text:
			return i
	return 0  # คืนค่า 0 ถ้าไม่พบ (ค่าเริ่มต้น)

func _on_cancel_settings_pressed():
	var max_players_index = get_index_for_max_players(original_max_players)
	max_players_option.select(max_players_index)
	max_players_option.queue_redraw()

	var mode_index = get_index_from_code(MODE_CODES, original_mode)
	mode_option.select(mode_index)
	mode_option.queue_redraw()

	var status_index = get_index_from_code(STATUS_CODES, original_status)
	status_option.select(status_index)
	status_option.queue_redraw()

	var t_time = get_item_index_by_text(t_time_opp, str(original_t_time).strip_edges())
	t_time_opp.select(t_time)
	t_time_opp.queue_redraw()
	
	_on_status_option_changed(status_index)
	
	if original_status == "Private":
		password_input.text = current_password
	else:
		password_input.text = ""
		current_password = ""


func _on_avatar_pressed(mode: String, all_players: Array , what) -> void:
	var count = min(leader_options.size(), buttons.size())

	for i in count:
		var btn: BaseButton = buttons[i]
		var leader_name = leader_options[i]

		btn.set_meta("leader_name", leader_name)

		btn.disabled = false
		print("✅✅✅✅✅✅✅✅✅mode: ",mode+"      all_players: ",all_players)

		# โหมด Unique: ถ้ามีคนใช้ leader นี้แล้ว (และไม่ใช่เรา) ให้ disable
		if mode == "Unique":
			for p in all_players:
				if p.leader_avatar == leader_name:
					btn.disabled = true
					break

		# ล้างการเชื่อมต่อเก่า แล้วเชื่อมใหม่ โดย bind ปุ่มเข้ามาใน handler
		if btn.pressed.is_connected(_on_meta_pressed):
			btn.pressed.disconnect(_on_meta_pressed)
		btn.pressed.connect(_on_meta_pressed.bind(btn, what))

	# เปิด popup ให้เลือก
	leader_popup.popup_centered()

func _on_meta_pressed(btn: BaseButton, what) -> void:
	var type
	if not btn.has_meta("leader_name"):
		push_warning("Button missing 'leader_name' metadata")
		return

	var new_leader := String(btn.get_meta("leader_name"))
	

	var ws_manager = get_node("/root/main/ws_manager")
	if what == "human":
		type = "change-leader"
		my_leader_avatar = new_leader
	elif what == "bot":
		type = "add-bot"
	ws_manager.send_message(type, {
		"room_id": room_id,
		"new_leader": new_leader,  # ← จะได้เป็น "Emperor_Caesar" ฯลฯ
	})

	leader_popup.hide()
	
func _on_random_mode_bot(mode) -> void:
	var type
	

	var ws_manager = get_node("/root/main/ws_manager")
	
	
	type = "add-bot"
	ws_manager.send_message(type, {
		"room_id": room_id,
		"new_leader": "",  # ← จะได้เป็น "Emperor_Caesar" ฯลฯ
	})



func _on_apply_settings_pressed():
	# ดึง index ที่เลือก
	var max_index = max_players_option.get_selected()
	var mode_index = mode_option.get_selected()
	var status_index = status_option.get_selected()

	# map index -> code/value ที่จะส่งให้ server
	var new_max = MAX_PLAYER_VALUES[max_index]          # 2 / 3 / 4
	var new_mode = MODE_CODES[mode_index]              # "Repeatable" / "Random" / "Unique"
	var new_status = STATUS_CODES[status_index]        # "Public" / "Private"

	var ws_manager = get_node("/root/main/ws_manager")

	var update_data = {
		"room_id": room_id,
		"max_players": new_max,
		"mode": new_mode,
		"status": new_status,
		"t_time": turn_time
	}

	if new_status == "Private":
		var pw = password_input.text.strip_edges()
		if pw.length() >= 4:
			update_data["password"] = pw
			main_node.set_room_pass(pw)
		else:
			print("Password must be at least 4 characters long.")
			return

	ws_manager.send_message("update-room-settings", update_data)

	# อัพเดต original ค่าปัจจุบัน (เก็บเป็น code อังกฤษ)
	original_max_players = new_max
	original_mode = new_mode
	original_status = new_status




func _on_ready_pressed():
	is_ready = !is_ready
	
	if is_ready and original_mode != "Random":
		if my_leader_avatar == "":
			is_ready = false
			noautoclose_popup.show_error("Please choose a leader first.")
			return
	
	ready_button.text = "Waiting" if is_ready else "Ready"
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
	chat_display.append_text("[color=black][%s][/color] [color=blue]%s[/color]: %s\n" % [time, sender, message])
	chat_display.scroll_to_line(chat_display.get_line_count() - 1)

func _on_close_leader_popup_pressed() -> void:
	leader_popup.hide()


func _on_add_bot_pressed(mode: String, all_players: Array) -> void:
	_on_avatar_pressed(mode, all_players, "bot")
	#var ws_manager = get_node("/root/main/ws_manager")
	#ws_manager.send_message("add-bot", {
		#"room_id": room_id
	#})

func _on_kick_bot_pressed(uid) -> void:
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("kick-bot", {
		"room_id": room_id,
		"uid": uid
	})

func _on_turn_time_item_selected(index: int) -> void:
	turn_time = [5,10,20,30,40,50,60][index]
