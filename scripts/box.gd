extends PopupPanel


func _on_popup_hide() -> void:
	var game = get_node("/root/main/scene_holder/game")
	var p_o = game.player_orders_new
	#for p in p_o:
		#
		#print("❌❌❌p:",p)
		#var button = get_node("/root/main/scene_holder/game/" +str(p)+"/HBoxContainer2/Panel5/box")
		#
		#button.button_pressed = false
