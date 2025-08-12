# ws_handle.gd
extends Node2D

@onready var autoclose_popup = get_node("/root/main/autoclose_popup")
@onready var noautoclose_popup = get_node("/root/main/noautoclose_popup")
#var 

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
	noautoclose_popup.show_error("❌ WebSocket disconnected")

func _on_ws_error(error: String):
	print("❌ WebSocket error: %s" % error)
	noautoclose_popup.show_error("❌ WebSocket error: %s" % error)
