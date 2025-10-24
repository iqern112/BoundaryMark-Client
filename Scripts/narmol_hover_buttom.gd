# res://scripts/UiSfxAnimatedButton.gd
extends Button

# ===== เสียง (ต้องมี Autoload ชื่อ Sfx และตั้ง cache ใน Sfx.gd แล้ว) =====
@export var click_sound: String = "ui_click"
@export var hover_sound: String = "ui_hover"

# ===== แอนิเมชันขยายตอนโฮเวอร์ =====
@export var hover_scale: Vector2 = Vector2(1.1, 1.1)
@export var tween_time: float = 0.15
@export var tween_trans: Tween.TransitionType = Tween.TRANS_QUAD
@export var tween_ease: Tween.EaseType = Tween.EASE_OUT

var _base_scale: Vector2
var _tween: Tween

func _ready() -> void:
	_base_scale = scale

	# ต่อสัญญาณ
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_pressed)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)

	# เผื่อปุ่ม Disabled ตอนเริ่ม ให้รีเซ็ตสเกล
	if disabled:
		scale = _base_scale

func _on_mouse_entered() -> void:
	# เล่นเสียง hover
	#if hover_sound != "":
		#Sfx.play(hover_sound, -2.0)
	# ขยาย
	_play_scale_tween(hover_scale)

func _on_mouse_exited() -> void:
	# กลับสเกลเดิม
	_play_scale_tween(_base_scale, true)

func _on_focus_entered() -> void:
	# รองรับโฟกัสจากคีย์บอร์ด/จอย ให้ฟีลเดียวกับ hover
	if hover_sound != "":
		Sfx.play(hover_sound, -5.0)
	_play_scale_tween(hover_scale)

func _on_focus_exited() -> void:
	_play_scale_tween(_base_scale, true)

func _on_pressed() -> void:
	if click_sound != "":
		Sfx.play(click_sound, -10.0)
	# ถ้าอยากให้เด้งกลับไวตอนกด ให้ปลดคอมเมนต์สองบรรทัดนี้
	# _play_scale_tween(_base_scale, true)

func _play_scale_tween(target: Vector2, pop_back: bool = false) -> void:
	# ฆ่า tween เก่าเพื่อไม่ให้ซ้อน
	if _tween and _tween.is_running():
		_tween.kill()

	_tween = get_tree().create_tween()
	_tween.set_trans(tween_trans).set_ease(tween_ease)
	_tween.tween_property(self, "scale", target, tween_time)

	# ถ้าอยากได้เอฟเฟกต์ “ดีดกลับ” ตอนคืนสเกล
	if pop_back and tween_trans != Tween.TRANS_BACK:
		_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
