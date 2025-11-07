extends Control
@onready var main_node = get_node("/root/main")

func _on_yes_pressed() -> void:
	var game = get_node("/root/main/scene_holder/game")
	var roomid = game.room_id
	var ws_manager = get_node("/root/main/ws_manager")
	var data = {
	
	"room_id": game.room_id
	
	}
	ws_manager.send_message("leave_room", data)
	main_node._load_scene("lobby")
	var lobby = get_node("/root/main/scene_holder/lobby")
	var re_join = lobby.get_node("re_join")
	re_join.visible = true
	re_join.pressed.connect(lobby.re_join.bind(roomid))



func _on_no_pressed() -> void:
	$".".visible = false
	$"../leave".visible = true
	
