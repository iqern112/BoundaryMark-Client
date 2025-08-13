#lobby latest
extends Node2D

@onready var max_players_option: OptionButton = $create_room/VBoxContainer/max_playeropp
@onready var mode_option: OptionButton = $create_room/VBoxContainer/Mode_opp
@onready var status_option: OptionButton = $create_room/VBoxContainer/Statusopp
@onready var password_label: Label = $create_room/VBoxContainer/PasswordLabel
@onready var password_input: LineEdit = $create_room/VBoxContainer/PasswordInput
@onready var room_list_container: VBoxContainer = $room_list/ScrollContainer/VBoxContainer
@onready var join_password_popup: PopupPanel = $JoinPasswordPopup
@onready var join_password_input: LineEdit = $JoinPasswordPopup/VBoxContainer/PasswordInput
@onready var room_range_dropdown: OptionButton = $room_list/RoomRangeDropdown
@onready var error_popup = get_node("/root/main/noautoclose_popup")
@onready var ws_manager = get_node("/root/main/ws_manager")
@onready var profile_panel: PanelContainer = $ProfilePanel
@onready var username_label: Label = $ProfilePanel/VBoxContainer/UsernameLabel
@onready var title_label: Label = $ProfilePanel/VBoxContainer/TitleLabel
@onready var win_rate_label: Label = $ProfilePanel/VBoxContainer/WinRateLabel
@onready var total_games_label: Label = $ProfilePanel/VBoxContainer/TotalGamesLabel
@onready var change_username_button: Button = $ProfilePanel/VBoxContainer/ChangeUsernameButton
@onready var leaderboard_label: RichTextLabel = $LeaderboardPanel/VBoxContainer/LeaderboardLabel
@onready var change_username_popup: PopupPanel = $ChangeUsernamePopup
@onready var username_input: LineEdit = $ChangeUsernamePopup/VBoxContainer/UsernameInput
@onready var confirm_username_button: Button = $ChangeUsernamePopup/VBoxContainer/HBoxContainer/ConfirmButton
@onready var cancel_username_button: Button = $ChangeUsernamePopup/VBoxContainer/HBoxContainer/CancelButton
const ROOM_TEMPLATE = preload("res://Scenes/room_template.tscn")
@onready var main_node = get_node("/root/main")

var max_player_in_room: int = 2
var selected_mode: String = "Repeatable leaders"
var selected_status: String = "Public"
var my_room_id: String = ""
var my_uid: String = ""
var pending_room_id: String = ""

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
		[leaderboard_label, "leaderboard_label"],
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
	max_players_option.add_item("max 2 player", 2)
	max_players_option.add_item("max 3 player", 3)
	max_players_option.add_item("max 4 player", 4)
	max_players_option.select(0)
	
	mode_option.add_item("Repeatable leaders", 0)
	mode_option.add_item("Random leader", 1)
	mode_option.add_item("Unique leader", 2)
	mode_option.select(0)
	
	status_option.add_item("Public", 0)
	status_option.add_item("Private", 1)
	status_option.select(0)
	
	room_range_dropdown.add_item("Rooms 1-20", 0)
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
	join_password_popup.get_node("VBoxContainer/Join").pressed.connect(_on_confirm_join_pressed)#อาจต้องแก้
	join_password_popup.get_node("VBoxContainer/Cancel").pressed.connect(_on_cancel_join_pressed)#อาจต้องแก้
	change_username_button.pressed.connect(_on_change_username_button_pressed)
	confirm_username_button.pressed.connect(_on_confirm_username_pressed)
	cancel_username_button.pressed.connect(_on_cancel_username_pressed)
	
	# ขอข้อมูลโปรไฟล์และ leaderboard ทันทีหลัง _ready
	ws_manager.send_message("request-profile", {})
	ws_manager.send_message("request-leaderboard", {})
	ws_manager.send_message("request-lobby-state", {"range": "1-20"})
	
	# ตรวจสอบ visibility และการตั้งค่า BBCode ของ Leaderboard
	if not leaderboard_label.visible:
		print("⚠️ Warning: leaderboard_label is not visible")
		leaderboard_label.visible = true
	if not leaderboard_label.bbcode_enabled:
		print("⚠️ Warning: leaderboard_label.bbcode_enabled is false")
		leaderboard_label.bbcode_enabled = true

func _on_max_players_selected(index: int) -> void:
	max_player_in_room = [2, 3, 4][index]

func _on_mode_selected(index: int) -> void:
	selected_mode = ["Repeatable leaders", "Random leader", "Unique leader"][index]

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
			username_label.text = "ผู้เล่น: %s" % data.username
			if error_popup:
				error_popup.show_error("✅ Username changed to %s" % data.username)
			else:
				print("✅ Username changed to %s" % data.username)
		"game-ended":
			update_profile(data.profile)
			ws_manager.send_message("request-leaderboard", {})

func update_profile(profile: Dictionary) -> void:
	if not is_instance_valid(username_label) or not is_instance_valid(title_label) or \
	   not is_instance_valid(win_rate_label) or not is_instance_valid(total_games_label):
		if error_popup:
			error_popup.show_error("❌ Error: Profile labels are null")
		else:
			print("❌ Error: Profile labels are null")
		return
	
	username_label.text = "ผู้เล่น: %s" % profile.username
	title_label.text = "ฉายา: %s (%d)" % [profile.title, profile.score]
	var win_rate = (float(profile.wins) / profile.total_games * 100.0) if profile.total_games > 0 else 0.0
	win_rate_label.text = "อัตราชนะ: %.0f%%" % win_rate
	total_games_label.text = "เล่นทั้งหมด: %d" % profile.total_games

func update_leaderboard(entries: Array) -> void:
	if not is_instance_valid(leaderboard_label):
		if error_popup:
			error_popup.show_error("❌ Error: leaderboard_label is null")
		else:
			print("❌ Error: leaderboard_label is null")
		return
	
	var text = "[center][b]🏆 Leaderboard 🏆[/b][/center]\n"
	for i in range(min(entries.size(), 5)):
		var entry = entries[i]
		var color = "#000000" # ดำ
		if i == 0:
			color = "#FFD700" # ทอง
		elif i == 1:
			color = "#C0C0C0" # เงิน
		elif i == 2:
			color = "#CD7F32" # ทองแดง
		text += "[color=%s]อันดับ %d: %-20s %.0f[/color]\n" % [color, i + 1, entry.username, entry.score]
	leaderboard_label.text = text if entries.size() > 0 else "[center][b]🏆 Leaderboard 🏆[/b][/center]\nไม่มีข้อมูล Leaderboard"
	leaderboard_label.visible = true
	print("📊 Updated leaderboard with %d entries" % entries.size())
	print("📄 Leaderboard text: %s" % leaderboard_label.text)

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
		print("🔍 Processing room: %s" % JSON.stringify(room))
		var panel: PanelContainer = ROOM_TEMPLATE.instantiate()
		room_list_container.add_child(panel)
		
		var room_id_label: Label = panel.get_node("VBoxContainer/HBoxContainer/RoomIDLabel")
		var number_label: Label = panel.get_node("VBoxContainer/HBoxContainer/PlayersNumber")
		var mode_label: Label = panel.get_node("VBoxContainer/HBoxContainer/mode")
		var status_label: Label = panel.get_node("VBoxContainer/HBoxContainer/status")
		var join_button: Button = panel.get_node("VBoxContainer/HBoxContainer/join")
		
		if not is_instance_valid(room_id_label) or not is_instance_valid(number_label) or \
		   not is_instance_valid(mode_label) or not is_instance_valid(status_label) or \
		   not is_instance_valid(join_button):
			if error_popup:
				error_popup.show_error("❌ Error: Invalid node in room_template.tscn for room %s" % room.room_id)
			else:
				print("❌ Error: Invalid node in room_template.tscn for room %s" % room.room_id)
			panel.queue_free()
			continue
		
		room_id_label.text = "Room ID: %s" % room.room_id
		number_label.text = "%d/%d" % [room.players, room.max_players]
		mode_label.text = "Mode: %s" % (room.mode if room.has("mode") else "Repeatable leaders")
		var status = room.status if room.has("status") else "Public"
		status_label.text = "Status: %s" % status
		if status == "Private":
			status_label.modulate = Color.RED
		else:
			status_label.modulate = Color.WHITE
		join_button.disabled = (room.players >= room.max_players)
		
		join_button.connect("pressed", Callable(self, "_on_room_button_pressed").bind(room.room_id, status))
		
		panel.show()

func _on_create_room_pressed() -> void:
	$create_room.popup()

#func _on_create_pressed() -> void:
	#if selected_status == "Private" and (password_input.text.strip_edges().length() < 4 or password_input.text.contains(" ")):
		#if error_popup:
			#error_popup.show_error("❌ Password must be at least 4 characters and no spaces")
		#else:
			#print("❌ Password must be at least 4 characters and no spaces")
		#return
	#
	#var message = {
		#"max_players": max_player_in_room,
		#"mode": selected_mode,
		#"status": selected_status,
		#"turn_time": 30,
		#"extra_time": 10
	#}
	#if selected_status == "Private":
		#message.password = password_input.text.strip_edges()
	#main_node.set_room_pass(password)
	#print("📤 Sending create-room: %s" % message)
	#ws_manager.send_message("create-room", message)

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
		"turn_time": 30,
		"extra_time": 10
	}

	if selected_status == "Private":
		var password = password_input.text.strip_edges()
		message.password = password
		# เก็บรหัสใน main เพื่อไปใช้ตอนเข้า room
		main_node.set_room_pass(password)
		print("66666666666666666666666"+password)
	else:
		# ถ้าห้อง public ก็เก็บค่าว่าง
		main_node.set_room_pass("")

	print("📤 Sending create-room: %s" % message)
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

func _on_test_pressed() -> void:
	var test_lobby_state = {
		"type": "lobby-state",
		"rooms": [
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "4", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "5", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "6", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "7", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
		]
	}
	_on_ws_message_received(test_lobby_state)
	# Test Leaderboard with 0 entries
	var test_empty_leaderboard = {
		"type": "leaderboard",
		"entries": []
	}
	_on_ws_message_received(test_empty_leaderboard)
	# Test Leaderboard with 2 entries
	var test_two_entries = {
		"type": "leaderboard",
		"entries": [
			{"username": "Player_wgSz", "score": 100, "title": "นักรบ"},
			{"username": "dash2", "score": 50, "title": "ทหารใหม่"}
		]
	}
	_on_ws_message_received(test_two_entries)
	# Test Leaderboard with 5 entries
	var test_five_entries = {
		"type": "leaderboard",
		"entries": [
			{"username": "Player_wgSz", "score": 100, "title": "นักรบ"},
			{"username": "dash2", "score": 50, "title": "ทหารใหม่"},
			{"username": "Player_abc", "score": 30, "title": "ทหารใหม่"},
			{"username": "Player_def", "score": 20, "title": "ทหารใหม่"},
			{"username": "Player_ghi", "score": 10, "title": "ทหารใหม่"}
		]
	}
	_on_ws_message_received(test_five_entries)
	# Test Leaderboard with 7 entries
	var test_seven_entries = {
		"type": "leaderboard",
		"entries": [
			{"username": "Player_wgSz", "score": 100, "title": "นักรบ"},
			{"username": "dash2", "score": 50, "title": "ทหารใหม่"},
			{"username": "Player_abc", "score": 30, "title": "ทหารใหม่"},
			{"username": "Player_def", "score": 20, "title": "ทหารใหม่"},
			{"username": "Player_ghi", "score": 10, "title": "ทหารใหม่"},
			{"username": "Player_jkl", "score": 5, "title": "ทหารใหม่"},
			{"username": "Player_mno", "score": 0, "title": "ทหารใหม่"}
		]
	}
	_on_ws_message_received(test_seven_entries)
