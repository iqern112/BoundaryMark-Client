# res://scripts/SfxVolumeSlider.gd
extends HSlider

@export var audio_bus_name: String = "SFX"   # ตั้งชื่อ Bus ที่อยากคุม (เช่น "SFX")
@export var save_settings: bool = true       # บันทึกค่าไว้ใช้ครั้งถัดไปไหม
@export var save_category: String = "audio"
@export var save_key: String = "sfx_linear"  # คีย์สำหรับเก็บค่า 0..1

const MIN_DB: float = -80.0  # dB ต่ำสุดแทน mute (กัน -INF)

var audio_bus_id: int = -1
var _loading: bool = false

func _ready() -> void:
	# หา bus id
	audio_bus_id = AudioServer.get_bus_index(audio_bus_name)
	if audio_bus_id == -1:
		push_warning("Audio bus '%s' not found" % audio_bus_name)
		# HSlider ไม่มี 'disabled' -> ใช้ editable/mouse_filter แทน
		editable = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		return

	# ตั้งช่วงสไลเดอร์ 0..1
	min_value = 0.0
	max_value = 1.0
	step = 0.01

	# ต่อสัญญาณ (เผื่อไม่ได้ connect ใน Inspector)
	value_changed.connect(_on_value_changed)

	if is_equal_approx(float(value), 0.0):
		var current_db: float = AudioServer.get_bus_volume_db(audio_bus_id)
		var lin_from_bus: float = db_to_linear(current_db)
		value = clamp(lin_from_bus, 0.0, 1.0)

	_loading = false
	_apply_volume_from_slider()  # ใช้ค่าที่กำหนดทันที

func _on_value_changed(new_value: float) -> void:
	if _loading:
		return
	_apply_volume_from_slider()

func _apply_volume_from_slider() -> void:
	var lin: float = clamp(float(value), 0.0, 1.0)
	# กัน -INF: ถ้าต่ำมากให้แทนด้วย MIN_DB และ mute bus
	var db: float = MIN_DB if lin <= 0.001 else linear_to_db(lin)
	AudioServer.set_bus_volume_db(audio_bus_id, db)
	AudioServer.set_bus_mute(audio_bus_id, lin <= 0.001)
