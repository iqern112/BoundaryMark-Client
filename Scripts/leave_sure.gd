extends Control
@onready var main_node = get_node("/root/main")



func _on_yes_pressed() -> void:
	var game = get_node("/root/main/scene_holder/game")
	var ws_manager = get_node("/root/main/ws_manager")
	var data = {
	
	"room_id": game.room_id
	
	}
	ws_manager.send_message("leave_room", data)
	main_node._load_scene("lobby")


func _on_no_pressed() -> void:
	var game = get_node("/root/main/scene_holder/game")
	
	var leave = get_node("/root/main/scene_holder/game/LeaveSure")
		
	leave.queue_free()
