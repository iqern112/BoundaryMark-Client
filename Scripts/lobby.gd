extends Node2D

@onready var max_players_option: OptionButton = $create_room/VBoxContainer/max_playeropp
@onready var mode_option: OptionButton = $create_room/VBoxContainer/Mode_opp
@onready var status_option: OptionButton = $create_room/VBoxContainer/Statusopp
@onready var password_label: Label = $create_room/VBoxContainer/PasswordLabel
@onready var password_input: LineEdit = $create_room/VBoxContainer/PasswordInput
@onready var room_list_container: VBoxContainer = $room_list/ScrollContainer/VBoxContainer
@onready var join_password_popup: PopupPanel = $JoinPasswordPopup
@onready var join_password_input: LineEdit = $JoinPasswordPopup/VBoxContainer/PasswordInput

const ROOM_TEMPLATE = preload("res://Scenes/room_template.tscn")
@onready var error_popup = get_node("/root/main/noautoclose_popup")

var max_player_in_room: int = 2
var selected_mode: String = "Classic"
var selected_status: String = "Public"
var my_room_id: String = ""
var my_uid: String = ""
var pending_room_id: String = ""
var room_instances: Dictionary = {} # เก็บ instance ของ PanelContainer โดยใช้ room_id เป็นคีย์
var room_pool: Array[PanelContainer] = [] # Object Pool สำหรับ reuse instance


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
	if not ROOM_TEMPLATE:
		if error_popup:
			error_popup.show_error("❌ Error: Failed to load room_template.tscn")
		else:
			print("❌ Error: Failed to load room_template.tscn")
		return
	
	# สร้าง Object Pool
	for i in range(20):
		var panel = ROOM_TEMPLATE.instantiate()
		panel.hide()
		room_pool.append(panel)
		room_list_container.add_child(panel)
	
	# ตั้งค่า OptionButton
	max_players_option.add_item("max 2 player", 2)
	max_players_option.add_item("max 3 player", 3)
	max_players_option.add_item("max 4 player", 4)
	max_players_option.select(0)
	
	mode_option.add_item("Classic", 0)
	mode_option.add_item("Quick", 1)
	mode_option.add_item("Custom", 2)
	mode_option.select(0)
	
	status_option.add_item("Public", 0)
	status_option.add_item("Private", 1)
	status_option.select(0)
	
	password_label.visible = false
	password_input.visible = false
	join_password_popup.hide()
	
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	
	max_players_option.item_selected.connect(_on_max_players_selected)
	mode_option.item_selected.connect(_on_mode_selected)
	status_option.item_selected.connect(_on_status_selected)
	$JoinPasswordPopup/VBoxContainer/Join.pressed.connect(_on_confirm_join_pressed)
	$JoinPasswordPopup/VBoxContainer/Cancel.pressed.connect(_on_cancel_join_pressed)

func _on_max_players_selected(index: int) -> void:
	max_player_in_room = [2, 3, 4][index]

func _on_mode_selected(index: int) -> void:
	selected_mode = ["Classic", "Quick", "Custom"][index]

func _on_status_selected(index: int) -> void:
	selected_status = ["Public", "Private"][index]
	password_label.visible = selected_status == "Private"
	password_input.visible = selected_status == "Private"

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
			$PopupPanel.hide()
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
	
	# สร้างเซ็ตของ room_id จาก lobby_state
	var new_room_ids: Array = []
	for room in lobby_state.rooms:
		new_room_ids.append(room.room_id)
	
	# ลบ instance ของห้องที่ไม่มีอยู่ใน lobby_state
	for room_id in room_instances.keys():
		if not new_room_ids.has(room_id):
			var panel = room_instances[room_id]
			panel.hide()
			room_pool.append(panel)
			room_instances.erase(room_id)
	
	# อัปเดตหรือเพิ่มห้อง
	for room in lobby_state.rooms:
		var panel: PanelContainer
		if room_instances.has(room.room_id):
			# ห้องมีอยู่แล้ว อัปเดตข้อมูล
			panel = room_instances[room.room_id]
		else:
			# ห้องใหม่ ดึงจาก pool หรือสร้างใหม่
			if room_pool.size() > 0:
				panel = room_pool.pop_back()
			else:
				panel = ROOM_TEMPLATE.instantiate()
				room_list_container.add_child(panel)
			room_instances[room.room_id] = panel
		
		# อัปเดตข้อมูลใน panel
		var room_id_label: Label = panel.get_node("scene_holder/lobby/room_list/ScrollContainer/VBoxContainer/RoomTemplate/HBoxContainer/VBoxContainer/RoomIDLabel")
		var number_label: Label = panel.get_node("scene_holder/lobby/room_list/ScrollContainer/VBoxContainer/RoomTemplate/HBoxContainer/VBoxContainer/PlayersNumber")
		var mode_label: Label = panel.get_node("scene_holder/lobby/room_list/ScrollContainer/VBoxContainer/RoomTemplate/HBoxContainer/mode")
		var status_label: Label = panel.get_node("scene_holder/lobby/room_list/ScrollContainer/VBoxContainer/RoomTemplate/HBoxContainer/status")
		var join_button: Button = panel.get_node("scene_holder/lobby/room_list/ScrollContainer/VBoxContainer/RoomTemplate/HBoxContainer/join")
		
		room_id_label.text = "Room ID: %s" % room.room_id
		number_label.text = "%d/%d" % [room.players, room.max_players]
		mode_label.text = "Mode: %s" % (room.mode if room.has("mode") else "Classic")
		var status = room.status if room.has("status") else "Public"
		status_label.text = "Status: %s" % status
		if status == "Private":
			status_label.modulate = Color.RED
		else:
			status_label.modulate = Color.WHITE
		join_button.disabled = (room.players >= room.max_players)
		
		# ลบการเชื่อมต่อเก่าและเชื่อมใหม่
		if join_button.is_connected("pressed", Callable(self, "_on_room_button_pressed")):
			join_button.disconnect("pressed", Callable(self, "_on_room_button_pressed"))
		join_button.connect("pressed", Callable(self, "_on_room_button_pressed").bind(room.room_id, status))
		
		panel.show()

func _on_create_room_pressed() -> void:
	$PopupPanel.popup()

func _on_create_pressed() -> void:
	if selected_status == "Private" and (password_input.text.strip_edges().length() < 4 or password_input.text.contains(" ")):
		var error_popup = get_node("/root/main/error_popup")
		if error_popup:
			error_popup.show_error("❌ Password must be at least 4 characters and no spaces")
		else:
			print("❌ Password must be at least 4 characters and no spaces")
		return
	
	var ws_manager = get_node("/root/main/ws_manager")
	var message = {
		"max_players": max_player_in_room,
		"mode": selected_mode,
		"status": selected_status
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
		var ws_manager = get_node("/root/main/ws_manager")
		ws_manager.send_message("join-room", {"room_id": room_id})

func _on_confirm_join_pressed() -> void:
	var password = join_password_input.text.strip_edges()
	if password.length() < 4 or password.contains(" "):
		var error_popup = get_node("/root/main/error_popup")
		if error_popup:
			error_popup.show_error("❌ Password must be at least 4 characters and no spaces")
		else:
			print("❌ Password must be at least 4 characters and no spaces")
		return
	var ws_manager = get_node("/root/main/ws_manager")
	ws_manager.send_message("join-room", {"room_id": pending_room_id, "password": password})

func _on_cancel_join_pressed() -> void:
	join_password_popup.hide()
	join_password_input.text = ""
	pending_room_id = ""


func _on_test_pressed() -> void:
	var test_lobby_state = {
		"type": "lobby-state",
		"rooms": [
			{"room_id": "room_1", "players": 2, "max_players": 4, "mode": "Classic", "status": "Public"},
			{"room_id": "room_2", "players": 1, "max_players": 3, "mode": "Quick", "status": "Private"},
			{"room_id": "room_3", "players": 3, "max_players": 3, "mode": "Custom", "status": "Private"}
		]
	}
	_on_ws_message_received(test_lobby_state)
