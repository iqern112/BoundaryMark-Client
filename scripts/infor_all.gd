# res://scripts/infor_all_hover.gd
extends Control

# ========== CONFIG ==========
@export var info_root_path := "/root/main/game_info/g_inforoot"
const INFO_PANEL_SCENE_PATH := "res://scenes/log_info.tscn"

# อัตราขยายเมื่อ hover แยกตามชนิด (คูณกับสเกลตั้งต้นของปุ่มนั้นๆ)
@export var hover_factor_token: float = 1.15
@export var hover_factor_land: float = 1.12
@export var hover_factor_leader: float = 1.18

@export var hover_tween_time := 0.08

# ดิกข้อมูล
@onready var all_in_box = preload("res://data/all_in_box.gd")

# โหนดที่มีลูกเป็นปุ่ม (token + land)
@onready var CONTAINERS := [
	$token,
	$Caesar_land, $Qin_land, $Ashoka_land, $Ramesses_land
]

# ปุ่มเดี่ยว (leader)
@onready var LEADERS := [
	$Caesar, $Qin, $Ashoka, $Ramesses
]

@onready var _info_panel_scene: PackedScene = preload(INFO_PANEL_SCENE_PATH)
var _info_panel_inst: PanelContainer = null

func _ready() -> void:
	_connect_all_buttons()

# -------- เชื่อมปุ่มทั้งหมด --------
func _connect_all_buttons() -> void:
	for box in CONTAINERS:
		if box == null: continue
		for child in box.get_children():
			if child is TextureButton:
				_connect_button(child as TextureButton)
	for n in LEADERS:
		if n is TextureButton:
			_connect_button(n as TextureButton)

func _connect_button(btn: TextureButton) -> void:
	# เก็บสเกลตั้งต้นครั้งเดียว (รองรับที่คุณตั้ง 0.9 / 1.3 / 1.0 ไว้แล้วใน Inspector)
	if not btn.has_meta("_base_scale"):
		btn.set_meta("_base_scale", btn.scale)

	# ให้ขยายจากกึ่งกลางปุ่ม
	btn.pivot_offset = btn.size * 0.5
	if not btn.resized.is_connected(_on_btn_resized.bind(btn)):
		btn.resized.connect(_on_btn_resized.bind(btn))

	# กันต่อซ้ำ
	if not btn.mouse_entered.is_connected(_on_mouse_entered.bind(btn)):
		btn.mouse_entered.connect(_on_mouse_entered.bind(btn))
	if not btn.mouse_exited.is_connected(_on_mouse_exited.bind(btn)):
		btn.mouse_exited.connect(_on_mouse_exited.bind(btn))

func _on_btn_resized(btn: TextureButton) -> void:
	btn.pivot_offset = btn.size * 0.5

# ====== 4 ฟังก์ชัน ======
func _on_player_hover_scale(btn: TextureButton) -> void:
	var base_scale: Vector2 = btn.get_meta("_base_scale", btn.scale)
	var typ := str(btn.get_meta("type", ""))  # "token" | "land" | "leader"
	var factor := _get_hover_factor(typ)
	var target := base_scale * factor
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target, hover_tween_time)

func _on_player_hover_not_scale(btn: TextureButton) -> void:
	var base_scale: Vector2 = btn.get_meta("_base_scale", btn.scale)
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", base_scale, hover_tween_time)

func _get_hover_factor(typ: String) -> float:
	match typ:
		"token":  return hover_factor_token
		"land", "land_mark": return hover_factor_land
		"leader": return hover_factor_leader
		_:        return 1.12  # ค่าเผื่อ

func _on_player_hover(btn: TextureButton) -> void:
	_show_info_for_button(btn)

func _on_player_not_hover(btn: TextureButton) -> void:
	_hide_info()

# ----- ตัวเชื่อมสัญญาณจริง -----
func _on_mouse_entered(btn: TextureButton) -> void:
	_on_player_hover_scale(btn)
	_on_player_hover(btn)

func _on_mouse_exited(btn: TextureButton) -> void:
	_on_player_hover_not_scale(btn)
	_on_player_not_hover(btn)

# ====== สร้าง/อัปเดตกล่อง Info ======
func _show_info_for_button(btn: TextureButton) -> void:
	_hide_info()

	var typ := str(btn.get_meta("type", ""))
	var key := str(btn.get_meta("card_name", ""))

	var title := ""
	var ability := ""
	var desc := ""

	match typ:
		"token":
			if all_in_box.TOKEN_INFO.has(key):
				title = str(all_in_box.TOKEN_INFO[key][0])
				ability = str(all_in_box.TOKEN_INFO[key][1])
				desc = str(all_in_box.TOKEN_INFO[key][2])
		"land", "land_mark":
			if all_in_box.WONDER_INFO.has(key):
				title = str(all_in_box.WONDER_INFO[key][0])
				ability = str(all_in_box.WONDER_INFO[key][1])
				desc = str(all_in_box.WONDER_INFO[key][2])
		"leader":
			if all_in_box.LEADER_INFO.has(key):
				title = str(all_in_box.LEADER_INFO[key][0])
				ability = str(all_in_box.LEADER_INFO[key][1])
				desc = str(all_in_box.LEADER_INFO[key][2])
		_:
			return

	var root := get_node_or_null(info_root_path)
	if root == null:
		push_warning("ไม่พบ info_root ที่: " + info_root_path)
		return

	_info_panel_inst = _info_panel_scene.instantiate()
	root.add_child(_info_panel_inst)
	root.z_index = 999999

	var log_name: Label = _info_panel_inst.get_node("VBoxContainer/name")
	var ability_text: Label = _info_panel_inst.get_node("VBoxContainer/ability_text")
	var description_text: Label = _info_panel_inst.get_node("VBoxContainer/description_text")
	log_name.text = title
	ability_text.text = ability
	description_text.text = desc

	await get_tree().process_frame
	var screen := get_viewport().get_visible_rect().size
	var panel_size := _info_panel_inst.size
	var btn_rect := btn.get_global_rect()

	var pos := btn_rect.position + Vector2(btn_rect.size.x + 8, -16)
	pos.x = clamp(pos.x, 0.0, screen.x - panel_size.x)
	pos.y = clamp(pos.y, 0.0, screen.y - panel_size.y)
	_info_panel_inst.position = pos

func _hide_info() -> void:
	if is_instance_valid(_info_panel_inst):
		_info_panel_inst.queue_free()
	_info_panel_inst = null
