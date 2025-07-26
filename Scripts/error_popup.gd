extends PopupPanel

@onready var show_message: Label = $VBoxContainer/ErrorMessage
@onready var close_button: Button = $VBoxContainer/CloseButton
@onready var auto_hide_timer: Timer = $VBoxContainer/AutoHideTimer

#signal error_shown(message: String)

func _ready():
	close_button.pressed.connect(_on_close_button_pressed)
	auto_hide_timer.timeout.connect(_on_auto_hide_timeout)

func show_noauto(message: String, auto_hide_duration: float = 0.0):
	var auto_close_popup = get_node("/root/main/auto_close_popup")
	if auto_close_popup and auto_close_popup.visible:
		auto_close_popup.hide()
	show_message.text = message
	popup_centered()
	if auto_hide_duration > 0.0:
		auto_hide_timer.wait_time = auto_hide_duration
		auto_hide_timer.start()
	else:
		auto_hide_timer.stop()
	#emit_signal("show_message", message)
	#print("❌ Error Popup: %s" % message)

func _on_close_button_pressed():
	hide()

func _on_auto_hide_timeout():
	hide()
