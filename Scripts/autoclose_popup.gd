extends PopupPanel

@onready var success_message: Label = $VBoxContainer/message
@onready var auto_hide_timer: Timer = $VBoxContainer/Timer
@onready var noautoclose_popup = get_node("/root/main/noautoclose_popup")

signal success_shown(message: String)

func _ready():
	auto_hide_timer.timeout.connect(_on_auto_hide_timeout)

func show_error_autoclose(message: String, duration: float = 2.0):
	if noautoclose_popup and noautoclose_popup.visible:
		noautoclose_popup.hide()
	success_message.text = message
	auto_hide_timer.wait_time = duration
	popup_centered()
	auto_hide_timer.start()
	emit_signal("success_shown", message)
	print("✅ Success Popup: %s" % message)

func _on_auto_hide_timeout():
	hide()
