extends PopupPanel

@onready var autoclose_message: Label = $VBoxContainer/Message
@onready var auto_hide_timer: Timer = $VBoxContainer/AutoHideTimer

#signal success_shown(message: String)

func _ready():
	auto_hide_timer.timeout.connect(_on_auto_hide_timeout)

func show_autoclose(message: String, duration: float = 2.0):
	var show_popup = get_node("/root/main/show_popup")
	if show_popup and show_popup.visible:
		show_popup.hide()
	autoclose_message.text = message
	auto_hide_timer.wait_time = duration
	popup_centered()
	auto_hide_timer.start()
	#emit_signal("autoclose_message", message)
	#print("✅ Success Popup: %s" % message)

func _on_auto_hide_timeout():
	hide()
