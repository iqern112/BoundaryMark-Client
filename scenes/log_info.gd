extends PopupPanel


func _on_popup_hide() -> void:
	var my_log_panel = get_node("/root/main/scene_holder/game/log")
	if my_log_panel != null:
		for child in my_log_panel.get_children():
				child.queue_free()
