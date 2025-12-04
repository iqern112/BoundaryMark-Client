# websocket_manager.gd
extends Node

signal ws_connected
signal ws_disconnected
signal ws_error(error: String)
signal ws_message_received(data: Dictionary)

var ws_client: WebSocketPeer = WebSocketPeer.new()
var is_ws_connected: bool = false
var id_token: String = ""
var is_authenticated: bool = false
var has_sent_auth: bool = false
var auth_timeout: float = 5.0
var last_auth_time: float = 0.0
var reconnect_attempts: int = 0
var max_reconnect_attempts: int = 10
var reconnect_delay: float = 0.5
var message_queue: Array = []

func _ready():
	set_process(false)

func _process(_delta):
	if is_ws_connected:
		ws_client.poll()
		var state = ws_client.get_ready_state()
		if state == WebSocketPeer.STATE_OPEN:
			if !is_authenticated && !has_sent_auth && !id_token.is_empty():
				send_auth_message()
				has_sent_auth = true
				last_auth_time = Time.get_ticks_msec() / 1000.0
			elif !is_authenticated && has_sent_auth:
				if (Time.get_ticks_msec() / 1000.0) - last_auth_time > auth_timeout:
					print("❌ Authentication timeout")
					emit_signal("ws_error", "Authentication timeout")
					attempt_reconnect()
			if is_authenticated && !message_queue.is_empty():
				flush_message_queue()
			while ws_client.get_available_packet_count():
				_on_data_received()
		elif state == WebSocketPeer.STATE_CLOSED:
			_on_connection_closed(false)
		elif state == WebSocketPeer.STATE_CLOSING:
			pass
		elif state == WebSocketPeer.STATE_CONNECTING:
			pass

func connect_to_websocket(token: String):
	if reconnect_attempts >= max_reconnect_attempts:
		print("❌ Max reconnect attempts reached")
		emit_signal("ws_error", "Max reconnect attempts reached")
		return
	id_token = token
	has_sent_auth = false
	#var url = "ws://localhost:8000"
	var url = "wss://node-auth-server-1.onrender.com"
	print("🔗 Attempting WebSocket connection to: %s" % url)
	var err = ws_client.connect_to_url(url)
	if err != OK:
		var error_msg = "WebSocket connect error: %s" % error_to_string(err)
		print("❌ %s" % error_msg)
		emit_signal("ws_error", error_msg)
		attempt_reconnect()
	else:
		is_ws_connected = true
		reconnect_attempts += 1
		set_process(true)
		print("✅ WebSocket connection initiated")

func disconnect_from_websocket():
	if is_ws_connected:
		ws_client.close()
		_on_connection_closed(true)

func send_auth_message():
	if id_token.is_empty():
		print("❌ No id_token for auth")
		return
	var auth_message = {
		"type": "authenticate",
		"id_token": id_token
	}
	var err = ws_client.send_text(JSON.stringify(auth_message))
	if err != OK:
		print("❌ Failed to send auth message: %s" % error_to_string(err))
		attempt_reconnect()
	else:
		print("📤 Sent auth message: %s" % auth_message)

func send_message(type: String, data: Dictionary):
	if !is_ws_connected || ws_client.get_ready_state() != WebSocketPeer.STATE_OPEN || !is_authenticated:
		print("⚠️ WebSocket not ready, queuing message: %s" % type)
		message_queue.append({"type": type, "data": data})
		if !is_ws_connected && reconnect_attempts < max_reconnect_attempts:
			attempt_reconnect()
		return
	data.type = type
	var json_str = JSON.stringify(data)
	var err = ws_client.send_text(json_str)
	if err != OK:
		print("❌ Failed to send message: %s" % error_to_string(err))
		message_queue.append({"type": type, "data": data})
	else:
		print("📤 Sent message: %s" % json_str)

func flush_message_queue():
	var failed_messages: Array = []
	for msg in message_queue:
		var type = msg.type
		var data = msg.data
		data.type = type
		var json_str = JSON.stringify(data)
		var err = ws_client.send_text(json_str)
		if err != OK:
			print("❌ Failed to send queued message: %s" % type)
			failed_messages.append(msg)
		else:
			print("📤 Sent queued message: %s" % json_str)
	message_queue = failed_messages

func attempt_reconnect():
	is_ws_connected = false
	is_authenticated = false
	has_sent_auth = false
	set_process(false)
	if reconnect_attempts >= max_reconnect_attempts:
		print("❌ Max reconnect attempts reached")
		emit_signal("ws_error", "Max reconnect attempts reached")
		return
	print("🔄 Attempting to reconnect WebSocket (Attempt %d/%d)" % [reconnect_attempts + 1, max_reconnect_attempts])
	await get_tree().create_timer(reconnect_delay).timeout
	if !id_token.is_empty():
		connect_to_websocket(id_token)

func _on_connection_closed(was_clean: bool):
	is_ws_connected = false
	is_authenticated = false
	has_sent_auth = false
	emit_signal("ws_disconnected")
	print("❌ WebSocket connection closed, clean: %s" % was_clean)
	attempt_reconnect()

func _on_data_received():
	var packet = ws_client.get_packet()
	if packet.is_empty():
		print("❌ Received empty packet")
		return
	var data_str = packet.get_string_from_utf8()
	var data = JSON.parse_string(data_str)
	if data == null:
		print("❌ Failed to parse JSON: %s" % data_str)
		return
	#print("📥 WebSocket data: %s" % data)
	if !data.has("type"):
		print("❌ Error: Message missing type: %s" % data)
		return
	if data.type == "auth-success":
		is_authenticated = true
		has_sent_auth = false
		reconnect_attempts = 0
		print("✅ WebSocket authenticated")
		emit_signal("ws_connected")
		if !message_queue.is_empty():
			flush_message_queue()
	elif data.type == "auth-error":
		print("❌ Authentication failed: %s" % data.error)
		emit_signal("ws_error", "Authentication failed: %s" % data.error)
		attempt_reconnect()
	else:
		emit_signal("ws_message_received", data)

func error_to_string(err: int) -> String:
	match err:
		ERR_CANT_CONNECT:
			return "Cannot connect to host"
		ERR_CANT_RESOLVE:
			return "Cannot resolve hostname"
		ERR_TIMEOUT:
			return "Connection timed out"
		ERR_INVALID_PARAMETER:
			return "Invalid parameter"
		_:
			return "Unknown error: %d" % err
