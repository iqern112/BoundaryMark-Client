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
const ROOM_TEMPLATE = preload("res://Scenes/room_template.tscn")

var max_player_in_room: int = 2
var selected_mode: String = "Repeatable leaders"
var selected_status: String = "Public"
var my_room_id: String = ""
var my_uid: String = ""
var pending_room_id: String = ""


func _ready() -> void:
	if not is_instance_valid(max_players_option):
		if error_popup:
			error_popup.show_error("❌ Error: max_players_option is null")
		else:
			print("❌ Error: max_players_option is null")
		return
	if not is_instance_valid(mode_option):
		if error_popup:
			error_popup.show_error("❌ Error: mode_option is null")
		else:
			print("❌ Error: mode_option is null")
		return
	if not is_instance_valid(status_option):
		if error_popup:
			error_popup.show_error("❌ Error: status_option is null")
		else:
			print("❌ Error: status_option is null")
		return
	if not is_instance_valid(room_list_container):
		if error_popup:
			error_popup.show_error("❌ Error: room_list_container is null")
		else:
			print("❌ Error: room_list_container is null")
		return
	if not is_instance_valid(join_password_popup):
		if error_popup:
			error_popup.show_error("❌ Error: join_password_popup is null")
		else:
			print("❌ Error: join_password_popup is null")
		return
	if not is_instance_valid(room_range_dropdown):
		if error_popup:
			error_popup.show_error("❌ Error: room_range_dropdown is null")
		else:
			print("❌ Error: room_range_dropdown is null")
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
	

	ws_manager.ws_message_received.connect(_on_ws_message_received)
	
	max_players_option.item_selected.connect(_on_max_players_selected)
	mode_option.item_selected.connect(_on_mode_selected)
	status_option.item_selected.connect(_on_status_selected)
	room_range_dropdown.item_selected.connect(_on_room_range_selected)
	$JoinPasswordPopup/VBoxContainer/Join.pressed.connect(_on_confirm_join_pressed)
	$JoinPasswordPopup/VBoxContainer/Cancel.pressed.connect(_on_cancel_join_pressed)
	
	# ขอ lobby-state ช่วงแรกทันที
	ws_manager.send_message("request-lobby-state", {"range": "1-20"})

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


func _on_ws_message_received(data: Dictionary):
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

func update_room_list(lobby_state: Dictionary):
	if not is_instance_valid(room_list_container):
		if error_popup:
			error_popup.show_error("❌ Error: room_list_container is null in update_room_list")
		else:
			print("❌ Error: room_list_container is null in update_room_list")
		return
	
	# ลบ instance เดิมทั้งหมด
	for child in room_list_container.get_children():
		child.queue_free()
	
	# สร้าง instance ใหม่สำหรับห้องในช่วงที่เลือก
	for room in lobby_state.rooms:
		var panel: PanelContainer = ROOM_TEMPLATE.instantiate()
		room_list_container.add_child(panel)
		
		# อัปเดตข้อมูลใน panel
		var room_id_label: Label = panel.get_node("VBoxContainer/HBoxContainer/RoomIDLabel")
		var number_label: Label = panel.get_node("VBoxContainer/HBoxContainer/PlayersNumber")
		var mode_label: Label = panel.get_node("VBoxContainer/HBoxContainer/mode")
		var status_label: Label = panel.get_node("VBoxContainer/HBoxContainer/status")
		var join_button: Button = panel.get_node("VBoxContainer/HBoxContainer/join")
		
		# ตรวจสอบว่าโหนดไม่เป็น null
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
		
		# เชื่อมสัญญาณ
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
		"turn_time": 30,
		"extra_time": 10
	}
	if selected_status == "Private":
		message.password = password_input.text.strip_edges()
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

func _on_test_pressed() -> void:
	var test_lobby_state = {
		"type": "lobby-state",
		"rooms": [
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
			{"room_id": "1", "players": 2, "max_players": 4, "mode": "Repeatable leaders", "status": "Public"},
			{"room_id": "2", "players": 1, "max_players": 3, "mode": "Random leader", "status": "Private"},
			{"room_id": "3", "players": 3, "max_players": 3, "mode": "Unique leader", "status": "Private"},
		]
	}
	_on_ws_message_received(test_lobby_state)


func _on_cancel_create_room_pressed() -> void:
	$create_room.hide()
