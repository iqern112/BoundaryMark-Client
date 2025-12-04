#lobby latest
extends Control

@onready var max_players_option: OptionButton = $create_room/Control/VBoxContainer/max_playeropp
@onready var mode_option: OptionButton = $create_room/Control/VBoxContainer/Mode_opp
@onready var status_option: OptionButton = $create_room/Control/VBoxContainer/Statusopp
@onready var password_label: Label = $create_room/Control/VBoxContainer/PasswordLabel
@onready var password_input: LineEdit = $create_room/Control/VBoxContainer/PasswordInput
@onready var room_list_container: VBoxContainer = $room_list/ScrollContainer/VBoxContainer
@onready var join_password_popup: PopupPanel = $JoinPasswordPopup
@onready var join_password_input: LineEdit = $JoinPasswordPopup/Control/VBoxContainer/PasswordInput
@onready var room_range_dropdown: OptionButton = $room_list/RoomRangeDropdown
@onready var error_popup = get_node("/root/main/noautoclose_popup")
@onready var ws_manager = get_node("/root/main/ws_manager")
@onready var profile_panel: TextureRect = $ProfilePanel
@onready var username_label: Label = $ProfilePanel/VBoxContainer/UsernameLabel
@onready var title_label: Label = $ProfilePanel/VBoxContainer/TitleLabel
@onready var win_rate_label: Label = $ProfilePanel/VBoxContainer/WinRateLabel
@onready var total_games_label: Label = $ProfilePanel/VBoxContainer/TotalGamesLabel
@onready var score_label: Label = $ProfilePanel/VBoxContainer/score
@onready var raking: TextureRect = $ranking
@onready var change_username_button: TextureButton = $ProfilePanel/ChangeUsernameButton
@onready var leaderboard_Container: VBoxContainer = $LeaderboardPanel/VBoxContainer
@onready var change_username_popup: PopupPanel = $ChangeUsernamePopup
@onready var username_input: LineEdit = $ChangeUsernamePopup/VBoxContainer/UsernameInput
@onready var confirm_username_button: Button = $ChangeUsernamePopup/VBoxContainer/HBoxContainer/ConfirmButton
@onready var cancel_username_button: Button = $ChangeUsernamePopup/VBoxContainer/HBoxContainer/CancelButton
@onready var time_t: OptionButton = $create_room/Control/VBoxContainer/turn_time
const ROOM_TEMPLATE = preload("res://scenes/room_template.tscn")
const LEADER_TEMPLATE = preload("res://scenes/leaderboard_lobby.tscn")
const ICON_SOLDIER   = preload("res://asset/lobby_page/ranking1.png")
const ICON_WARRIOR   = preload("res://asset/lobby_page/ranking2.png")
const ICON_COMMANDER = preload("res://asset/lobby_page/ranking3.png")
const ICON_GENERAL   = preload("res://asset/lobby_page/ranking4.png")
const ICON_MARSHAL   = preload("res://asset/lobby_page/ranking5.png")
@onready var main_node = get_node("/root/main")

var max_player_in_room: int = 2
var selected_mode: String = "Repeatable"
var selected_status: String = "Public"
var my_room_id: String = ""
var my_uid: String = ""
var pending_room_id: String = ""
var turn_time: int = 60

func _ready() -> void:
	# ตรวจสอบว่า node ไม่เป็น null
	var nodes = [
		[max_players_option, "max_players_option"],
		[mode_option, "mode_option"],
		[status_option, "status_option"],
		[room_list_container, "room_list_container"],
		[join_password_popup, "join_password_popup"],
		[room_range_dropdown, "room_range_dropdown"],
		[profile_panel, "profile_panel"],
		[username_label, "username_label"],
		[title_label, "title_label"],
		[win_rate_label, "win_rate_label"],
		[total_games_label, "total_games_label"],
		[change_username_button, "change_username_button"],
		[leaderboard_Container, "leaderboard_Container"],
		[change_username_popup, "change_username_popup"],
		[username_input, "username_input"],
		[confirm_username_button, "confirm_username_button"],
		[cancel_username_button, "cancel_username_button"],
	]
	for node in nodes:
		if not is_instance_valid(node[0]):
			if error_popup:
				error_popup.show_error("❌ Error: %s is null" % node[1])
			else:
				print("❌ Error: %s is null" % node[1])
			return
	if not ROOM_TEMPLATE:
		if error_popup:
			error_popup.show_error("❌ Error: Failed to load room_template.tscn")
		else:
			print("❌ Error: Failed to load room_template.tscn")
		return
	
	# ตั้งค่า OptionButton
	max_players_option.add_item("สูงสุด 2 คน", 2)
	max_players_option.add_item("สูงสุด 3 คน", 3)
	max_players_option.add_item("สูงสุด 4 คน", 4)
	max_players_option.select(0)
	
	mode_option.add_item("เลือกผู้นำซ้ำได้", 0)
	mode_option.add_item("สุ่มผู้นำ", 1)
	mode_option.add_item("เลือกผู้นำซ้ำไม่ได้", 2)
	mode_option.select(0)
	
	status_option.add_item("สาธารณะ", 0)
	status_option.add_item("ส่วนตัว", 1)
	status_option.select(0)
	
	room_range_dropdown.add_item("Rooms 21-40", 1)
	room_range_dropdown.add_item("Rooms 41-60", 2)
	room_range_dropdown.add_item("Rooms 61-80", 3)
	room_range_dropdown.add_item("Rooms 81-100", 4)
	room_range_dropdown.select(0)
	
	password_label.visible = false
	password_input.visible = false
	join_password_popup.hide()
	change_username_popup.hide()
	
	# เชื่อมสัญญาณ
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	max_players_option.item_selected.connect(_on_max_players_selected)
	mode_option.item_selected.connect(_on_mode_selected)
	status_option.item_selected.connect(_on_status_selected)
	room_range_dropdown.item_selected.connect(_on_room_range_selected)
	change_username_button.pressed.connect(_on_change_username_button_pressed)
	confirm_username_button.pressed.connect(_on_confirm_username_pressed)
	cancel_username_button.pressed.connect(_on_cancel_username_pressed)
	
	# ขอข้อมูลโปรไฟล์และ leaderboard ทันทีหลัง _ready
	ws_manager.send_message("request-profile", {})
	ws_manager.send_message("request-leaderboard", {})
	ws_manager.send_message("request-lobby-state", {"range": "1-20"})


func _on_max_players_selected(index: int) -> void:
	max_player_in_room = [2, 3, 4][index]

func _on_mode_selected(index: int) -> void:
	selected_mode = ["Repeatable", "Random", "Unique"][index]

func _on_status_selected(index: int) -> void:
	selected_status = ["Public", "Private"][index]
	password_label.visible = selected_status == "Private"
	password_input.visible = selected_status == "Private"

func _on_room_range_selected(index: int) -> void:
	var selected_range = ["1-20", "21-40", "41-60", "61-80", "81-100"][index]
	ws_manager.send_message("request-lobby-state", {"range": selected_range})

func _on_change_username_button_pressed() -> void:
	username_input.text = ""
	change_username_popup.popup_centered()

func _on_confirm_username_pressed() -> void:
	var new_username = username_input.text.strip_edges()
	if new_username.length() < 3 or new_username.length() > 20:
		if error_popup:
			error_popup.show_error("❌ Username must be 3-20 characters")
		else:
			print("❌ Username must be 3-20 characters")
		return
	ws_manager.send_message("set-username", {"username": new_username})
	change_username_popup.hide()

func _on_cancel_username_pressed() -> void:
	username_input.text = ""
	change_username_popup.hide()

func _on_ws_message_received(data: Dictionary) -> void:
	print("📥 Received message: %s" % data) # Debug log
	match data.type:
		"error":
			if error_popup:
				error_popup.show_error("❌ Error: %s" % data.error)
				if(data.error == "No room_id"):
					$re_join.visible = false
			else:
				print("❌ Error: %s" % data.error)
		"lobby-state":
			update_room_list(data)
		"room-created":
			my_room_id = data.room_id
			$create_room.hide()
			get_node("/root/main")._load_scene("room", {"room_id": my_room_id})
		"room-joined":
			my_room_id = data.room_id
			join_password_popup.hide()
			get_node("/root/main")._load_scene("room", {"room_id": my_room_id})
		"auth-success":
			my_uid = data.uid if data.has("uid") else my_uid
			#main_node.set_uid(my_uid)
			ws_manager.send_message("request-profile", {})
			ws_manager.send_message("request-leaderboard", {})
		"profile":
			update_profile(data.profile)
		"leaderboard":
			update_leaderboard(data.entries)
		"set-username-success":
			username_label.text = "Name: %s" % data.username
			if error_popup:
				error_popup.show_error("✅ Username changed to %s" % data.username)
			else:
				print("✅ Username changed to %s" % data.username)
		"game-ended":
			update_profile(data.profile)
			ws_manager.send_message("request-leaderboard", {})
		"re_connext":
			my_room_id = data.room_id
			join_password_popup.hide()
			get_node("/root/main")._load_scene("game", {"room_id": my_room_id})
		"can_re_join":
			var room_id = data.room_id
			var lobby = get_node("/root/main/scene_holder/lobby")
			var re_join = lobby.get_node("re_join")
			re_join.visible = true
			re_join.pressed.connect(lobby.re_join.bind(room_id))
			

func update_profile(profile: Dictionary) -> void:
	if not is_instance_valid(username_label) or not is_instance_valid(title_label) or \
	   not is_instance_valid(win_rate_label) or not is_instance_valid(total_games_label):
		if error_popup:
			error_popup.show_error("❌ Error: Profile labels are null")
		else:
			print("❌ Error: Profile labels are null")
		return
	
	username_label.text = "Name: %s" % profile.username
	title_label.text = "Title: %s" % profile.title
	var win_rate = (float(profile.wins) / profile.total_games * 100.0) if profile.total_games > 0 else 0.0
	win_rate_label.text = "Win: %.0f%%" % win_rate
	total_games_label.text = "Total: %d" % profile.total_games
	score_label.text = "score: %d" % profile.score
	match profile.title:
			"soldier":
				raking.texture = ICON_SOLDIER
			"warrior":
				raking.texture = ICON_WARRIOR
			"commander":
				raking.texture = ICON_COMMANDER
			"general":
				raking.texture = ICON_GENERAL
			"marshal":
				raking.texture = ICON_MARSHAL
			_:
				raking.texture = ICON_SOLDIER  # default กรณีไม่ตรง


func update_leaderboard(entries: Array) -> void:
	# เคลียร์ของเก่าก่อน
	for child in leaderboard_Container.get_children():
		child.queue_free()
	
	# จำกัดจำนวนสูงสุด 5 อันดับ
	for i in range(min(entries.size(), 5)):
		var entry = entries[i]
		var panel: Control = LEADER_TEMPLATE.instantiate()
		panel.size_flags_horizontal = 0
		panel.size_flags_vertical = 0
		leaderboard_Container.add_child(panel)
		
		# ดึง node ภายใน template
		var name_label: Label = panel.get_node("name")
		var score_label: Label = panel.get_node("score")
		var rank_icon: TextureRect = panel.get_node("rank_icon")

		# ตั้งค่าข้อความ
		name_label.text = "%s" % entry.username
		score_label.text = "%d" % entry.score

		# ตั้ง icon ตาม title
		match entry.title:
			"soldier":
				rank_icon.texture = ICON_SOLDIER
			"warrior":
				rank_icon.texture = ICON_WARRIOR
			"commander":
				rank_icon.texture = ICON_COMMANDER
			"general":
				rank_icon.texture = ICON_GENERAL
			"marshal":
				rank_icon.texture = ICON_MARSHAL
			_:
				rank_icon.texture = ICON_SOLDIER  # default กรณีไม่ตรง
		
		# แสดง panel
		panel.show()


func update_room_list(lobby_state: Dictionary) -> void:
	print("📥 Received lobby-state: %s" % JSON.stringify(lobby_state))
	if not is_instance_valid(room_list_container):
		if error_popup:
			error_popup.show_error("❌ Error: room_list_container is null in update_room_list")
		else:
			print("❌ Error: room_list_container is null in update_room_list")
		return
	
	for child in room_list_container.get_children():
		child.queue_free()
	
	for room in lobby_state.rooms:
		var panel: Control = ROOM_TEMPLATE.instantiate()
		panel.size_flags_horizontal = 0
		panel.size_flags_vertical = 0
		room_list_container.add_child(panel)
		
		var room_id_label: Label = panel.get_node("RoomIDLabel")
		var number_label: Label = panel.get_node("PlayersNumber")
		var mode_label: Label = panel.get_node("mode")
		var status_label: Label = panel.get_node("status")
		var join_button: TextureButton = panel.get_node("join")
		
		if not is_instance_valid(room_id_label) or not is_instance_valid(number_label) or \
		   not is_instance_valid(mode_label) or not is_instance_valid(status_label) or \
		   not is_instance_valid(join_button):
			if error_popup:
				error_popup.show_error("❌ Error: Invalid node in room_template.tscn for room %s" % room.room_id)
			else:
				print("❌ Error: Invalid node in room_template.tscn for room %s" % room.room_id)
			panel.queue_free()
			continue
		
		room_id_label.text = "R:%s" % room.room_id
		number_label.text = "%d/%d" % [room.players, room.max_players]
		mode_label.text = "%s" % (room.mode if room.has("mode") else "Repeatable")
		var status = room.status if room.has("status") else "Public"
		status_label.text = "%s" % status
		if status == "Private":
			status_label.modulate = Color.RED
		else:
			status_label.modulate = Color.WHITE
		join_button.disabled = (room.players >= room.max_players)
		
		join_button.connect("pressed", Callable(self, "_on_room_button_pressed").bind(room.room_id, status))
		panel.show()

func _on_create_room_pressed() -> void:
	$create_room.popup()

func _on_create_pressed() -> void:
	if selected_status == "Private" and (password_input.text.strip_edges().length() < 4 or password_input.text.contains(" ")):
		if error_popup:
			error_popup.show_error("❌ Password must be at least 4 characters and no spaces")
		else:
			print("❌ Password must be at least 4 characters and no spaces")
		return

	var message = {
		"max_players": max_player_in_room,
		"mode": selected_mode,
		"status": selected_status,
		"t_time": turn_time,
		"extra_time": 10
	}

	if selected_status == "Private":
		var password = password_input.text.strip_edges()
		message.password = password
		# เก็บรหัสใน main เพื่อไปใช้ตอนเข้า room
		main_node.set_room_pass(password)
	else:
		# ถ้าห้อง public ก็เก็บค่าว่าง
		main_node.set_room_pass("")
	ws_manager.send_message("create-room", message)


func _on_room_button_pressed(room_id: String, status: String) -> void:
	pending_room_id = room_id
	if status == "Private":
		join_password_popup.popup_centered()
	else:
		ws_manager.send_message("join-room", {"room_id": room_id})

func _on_confirm_join_pressed() -> void:
	var password = join_password_input.text.strip_edges()
	if password.length() < 4 or password.contains(" "):
		if error_popup:
			error_popup.show_error("❌ Password must be at least 4 characters and no spaces")
		else:
			print("❌ Password must be at least 4 characters and no spaces")
		return
	ws_manager.send_message("join-room", {"room_id": pending_room_id, "password": password})

func _on_cancel_join_pressed() -> void:
	join_password_popup.hide()
	join_password_input.text = ""
	pending_room_id = ""

func _on_cancel_create_room_pressed() -> void:
	$create_room.hide()


func _on_show_room_pressed() -> void:
	$room_list.show()
	$show_room.hide()


func _on_close_pressed() -> void:
	$room_list.hide()
	$show_room.show()


func _on_leader_select_pressed() -> void:
	$LeaderboardPanel.show()
	$leader_select.hide()


func _on_close_leader_pressed() -> void:
	$LeaderboardPanel.hide()
	$leader_select.show()


func _on_turn_time_item_selected(index: int) -> void:
	turn_time = [5,10,20,30,40,50,60][index]
	print(turn_time)
	
func re_join(roomid) -> void:
	ws_manager.send_message("re_connext", {"room_id": roomid})
