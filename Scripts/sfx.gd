extends Node

# โหลดไฟล์เสียงล่วงหน้า (แก้ path ให้ตรงโปรเจกต์)
var cache := {
	"click": preload("res://asset/sfx/c3.mp3"),
	"hover": preload("res://asset/sfx/c2.mp3"),
	"draw_card": preload("res://asset/sfx/card-sounds-35956.mp3"),
	"box_open": preload("res://asset/sfx/box.mp3"),
	"tada": preload("res://asset/sfx/tada.mp3"),
	"ah": preload("res://asset/sfx/ah.mp3"),
	"epic": preload("res://asset/sfx/epic.mp3")
}

# ตั้งค่าพูลลดการ new/delete บ่อยๆ
const POOL_SIZE := 8
var pool: Array[AudioStreamPlayer] = []
var next_idx := 0

func _ready() -> void:
	# เตรียม Audio Bus ชื่อ "SFX" ไว้ใน Audio > Bus Layout ด้วย
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		pool.append(p)

func play(name: String, volume_db := 0.0, pitch_scale := 1.0) -> void:
	if not cache.has(name):
		return
	var p := pool[next_idx]
	next_idx = (next_idx + 1) % POOL_SIZE
	p.stop()
	p.stream = cache[name]
	p.volume_db = volume_db
	p.pitch_scale = pitch_scale
	p.play()
