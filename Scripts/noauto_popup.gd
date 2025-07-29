extends PopupPanel

@onready var error_message: Label = $VBoxContainer/message
@onready var close_button: Button = $VBoxContainer/close
@onready var auto_hide_timer: Timer = $VBoxContainer/Timer
@onready var autoclose_popup = get_node("/root/main/autoclose_popup")

signal error_shown(message: String)

func _ready():
	close_button.pressed.connect(_on_close_button_pressed)
	auto_hide_timer.timeout.connect(_on_auto_hide_timeout)

func show_error(message: String, auto_hide_duration: float = 0.0):
	if autoclose_popup and autoclose_popup.visible:
		autoclose_popup.hide()
	error_message.text = message
	popup_centered()
	if auto_hide_duration > 0.0:
		auto_hide_timer.wait_time = auto_hide_duration
		auto_hide_timer.start()
		close_button.hide()
	else:
		auto_hide_timer.stop()
		close_button.show()
	emit_signal("error_shown", message)
	print("❌ Error Popup: %s" % message)

func _on_close_button_pressed():
	hide()

func _on_auto_hide_timeout():
	hide()
