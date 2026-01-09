# res://autoload/config_manager.gd  (ตั้งเป็น Autoload: ConfigManager)
extends Node
var CONFIG := {}

func _ready(): load_config()

func load_config():
	var path := "res://config/runtime.json"
	if not FileAccess.file_exists(path):
		push_error("❌ Missing runtime.json at " + path)
		CONFIG = {}
		return

	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("❌ Cannot open runtime.json")
		CONFIG = {}
		return

	var text := f.get_as_text()
	var data = JSON.parse_string(text)
	if data == null:
		push_error("❌ Failed to parse runtime.json (invalid JSON)")
		CONFIG = {}
		return

	if typeof(data) == TYPE_DICTIONARY:
		CONFIG = data
	else:
		push_error("❌ runtime.json must be a JSON object (dictionary)")
		CONFIG = {}


func get_api_base() -> String:
	var base := str(CONFIG.get("api_base", "")).strip_edges()
	if base.ends_with("/"): base = base.substr(0, base.length()-1)
	return base

func get_ws_url() -> String:
	return str(CONFIG.get("ws_url", "")) # e.g. "wss://node-auth-server-1.onrender.com"
