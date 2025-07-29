# auth_page.gd
extends Node2D

@onready var main_node = get_node("/root/main")
@onready var request: HTTPRequest = $HTTPRequest

@onready var login_mail = $login/login_backgound/in_mail
@onready var login_pass = $login/login_backgound/in_pass

@onready var register_mail = $register/login_backgound/in_mail
@onready var register_pass = $register/login_backgound/in_pass
@onready var register_confirmpass = $register/login_backgound/in_comfirmpass

@onready var autoclose_popup = get_node("/root/main/autoclose_popup")
@onready var noautoclose_popup = get_node("/root/main/noautoclose_popup")

var request_start_time: int
var id_token = null

func _ready():
	Firebase.Auth.login_succeeded.connect(on_login_succeeded)
	Firebase.Auth.signup_succeeded.connect(on_signup_succeeded)
	Firebase.Auth.login_failed.connect(on_login_failed)
	Firebase.Auth.signup_failed.connect(on_signup_failed)

func on_login_succeeded(auth: Dictionary):
	print("✅ Login Auth Object: %s" % auth)
	if auth.has("idtoken"):
		id_token = auth.idtoken
		print("✅ ID Token: %s" % id_token)
		send_token_to_server(id_token)
	else:
		print("❌ ไม่พบ id_token ใน auth")
		autoclose_popup.show_errorautoclose("❌ ไม่พบ id_token ใน auth")

func on_signup_succeeded(auth: Dictionary):
	print("✅ Signup Auth Object: %s" % auth)
	if auth.has("idtoken"):
		id_token = auth.idtoken
		print("✅ ID Token: %s" % id_token)
		Firebase.Auth.save_auth(auth)
		send_token_to_server(id_token)
	else:
		print("❌ ไม่พบ id_token ใน auth")
		autoclose_popup.show_errorautoclose("❌ ไม่พบ id_token ใน auth")

func on_login_failed(_code: int, message: String):
	print("❌ Login failed: %s (Code: %d)" % [message, _code])
	noautoclose_popup.show_error("❌ Login failed: %s (Code: %d)" % [message, _code])

func on_signup_failed(_code: int, message: String):
	print("❌ Signup failed: %s (Code: %d)" % [message, _code])
	noautoclose_popup.show_error("❌ Signup failed: %s (Code: %d)" % [message, _code])

func _on_sign_in_google_pressed():
	print("🔑 Google Sign-In pressed")
	var provider: AuthProvider = Firebase.Auth.get_GoogleProvider()
	if OS.get_name() == "Web":
		Firebase.Auth.set_redirect_uri("http://localhost:8060/index.html")
		Firebase.Auth.get_auth_with_redirect(provider)
	else:
		Firebase.Auth.get_auth_localhost(provider, 8060)

func send_token_to_server(id_token: String):
	print("⏱️ Start sending token")
	request_start_time = Time.get_ticks_msec()
	var url = "http://localhost:8000/verify"
	var headers = ["Content-Type: application/json"]
	var body = JSON.stringify({"idtoken": id_token})
	request.request_completed.connect(_on_token_verified, CONNECT_ONE_SHOT)
	var err = request.request(url, headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		print("❌ Failed to send request: %s" % error_to_string(err))
		noautoclose_popup.show_error("❌ Failed to send request: %s" % error_to_string(err))

# auth_page.gd
func _on_token_verified(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	var duration = Time.get_ticks_msec() - request_start_time
	print("✅ Token verified in %d ms" % duration)
	var response_text = body.get_string_from_utf8()
	print("📦 Response: %s" % response_text)
	var response = JSON.parse_string(response_text)
	if response_code == 200 && response.success:
		#state_label.text = "✅ ล็อกอินสำเร็จ: %s" % response.uid
		if id_token:
			print("🔗 Connecting to WebSocket with token")
			var ws_manager = get_node("/root/main/ws_manager")
			ws_manager.connect_to_websocket(id_token)
			ws_manager.ws_connected.connect(_on_ws_connected, CONNECT_ONE_SHOT)
			ws_manager.ws_error.connect(_on_ws_error, CONNECT_ONE_SHOT)
		else:
			print("❌ No id_token available")
			noautoclose_popup.show_error("❌ No id_token available")
	else:
		print("❌ Auth failed: %s" % response.error)
		noautoclose_popup.show_error("❌ Auth failed: %s" % response.error)

func _on_ws_connected():
	print("✅ WebSocket connected and authenticated")
	main_node._load_scene("lobby")

func _on_ws_error(error: String):
	print("❌ WebSocket connection failed: %s" % error)
	noautoclose_popup.show_error("❌ WebSocket connection failed: %s" % error)

func error_to_string(err: int) -> String:
	match err:
		ERR_CANT_CONNECT:
			return "Cannot connect to host"
		ERR_CANT_RESOLVE:
			return "Cannot resolve hostname"
		ERR_TIMEOUT:
			return "Connection timed out"
		_:
			return "Unknown error: %d" % err


func _on_anonymous_pressed() -> void:
	print("👤 Anonymous Sign-In pressed")
	Firebase.Auth.login_anonymous()


func _on_back_button_pressed() -> void:
	$login.visible = true
	$register.visible = false


func _on_register_buttom_pressed() -> void:
	var email = register_mail.text.strip_edges()
	var password = register_pass.text.strip_edges()
	var confirm = register_confirmpass.text.strip_edges()

	if email.is_empty() or password.is_empty() or confirm.is_empty():
		print("⚠️ กรุณากรอกข้อมูลให้ครบถ้วน")
		autoclose_popup.show_errorautoclose("⚠️ กรุณากรอกข้อมูลให้ครบถ้วน",1.5)
		return

	if password != confirm:
		print("❌ รหัสผ่านไม่ตรงกัน")
		autoclose_popup.show_errorautoclose("❌ รหัสผ่านไม่ตรงกัน",1.5)
		return

	print("📝 กำลังสมัคร: %s" % email)
	Firebase.Auth.signup_with_email_and_password(email, password)


func _on_login_button_pressed() -> void:
	var email = login_mail.text.strip_edges()
	var password = login_pass.text.strip_edges()

	if email.is_empty() or password.is_empty():
		print("⚠️ กรุณากรอกอีเมลและรหัสผ่าน")
		autoclose_popup.show_errorautoclose("⚠️ กรุณากรอกอีเมลและรหัสผ่าน",1.5)
		return

	print("🔐 กำลังล็อกอิน: %s" % email)
	Firebase.Auth.login_with_email_and_password(email, password)


func _on_toregister_buttom_pressed() -> void:
	$login.visible = false
	$register.visible = true
