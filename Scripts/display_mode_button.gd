extends OptionButton

func _ready():
	clear()
	add_item("Windowed")
	add_item("Fullscreen")
	# เช็คสถานะปัจจุบัน แล้วเลือกช้อยให้ตรง
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		select(1)
	else:
		select(0)

func _on_item_selected(index):
	match index:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
