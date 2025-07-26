# ws_handle.gd
extends Node

func _ready():
	await get_tree().process_frame
	var ws_manager = get_node("/root/main/ws_manager")
	if ws_manager:
		ws_manager.ws_connected.connect(_on_ws_connected)
		ws_manager.ws_disconnected.connect(_on_ws_disconnected)
		ws_manager.ws_error.connect(_on_ws_error)
		print("✅ ws_handle connected to ws_manager signals")
	else:
		print("❌ ws_manager not found")

func _on_ws_connected():
	print("✅ WebSocket connected")

func _on_ws_disconnected():
	print("❌ WebSocket disconnected")

func _on_ws_error(error: String):
	print("❌ WebSocket error: %s" % error)
