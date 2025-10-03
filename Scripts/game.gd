extends Node2D
#game in client
@onready var main_node = get_node("/root/main")
const player_panel_path = "res://Scenes/game_panel.tscn"
const player_land_panel_path = "res://Scenes/land.tscn"
const player_gold_panel_path = "res://Scenes/golden.tscn"
const leader_template = "res://Scenes/leader_template.tscn"
const log_info = "res://Scenes/log_info.tscn"
const count_deck = "res://Scenes/count_deck.tscn"
const moew_click = "res://Scenes/moew_click.tscn"
const end_game = "res://Scenes/end_game.tscn"
const player_board = "res://Scenes/player_board.tscn"
const card_scenes = "res://Scenes/card.tscn"
const card_token = "res://Scenes/card_token.tscn"
const box_scenes = "res://Scenes/box.tscn"

var ignore_toggle = true
var moew_can
var moew_click_cout = 0
var notdraw = 0
var no_finit = 0
var time_count: int = 0
var time = 30
var player_turn_num = 0
var player_turn_num_max = 1
var player_turn = 0
#var land_mark = ["The Great wall","The Great wall","The Great wall"]
var asset_gold_var = ["asset_1","asset_2","asset_4","asset_3"]
var science_gold_var = ["science_1","science_2","science_4","science_3"] 
var token_num = 0
var index = 1
var player_land = {}
var player_warScore = {}
var player_hand = {}
var center_token = {}
var player_token = {}
var player_discard = {}
var old_discard = []
var no_curet = {}
var my_player_id 
var num_p 
var all_info_p_card = {}
var player_orders_new = []
var player_orders = []
var player_deck_position = []
var player_penal_position = []
var penal_rotation = []
var central_deck_position = Vector2(805, 460)
var count_glod
var hight_gold_count
var room_id: String = ""
var current_turn
var ws_manager
var turn_old

@export var card_texture_path = "res://asset/"  # ตำแหน่งไฟล์รูปการ์ด
@onready var card_database = preload("res://data/card_data.gd")
@onready var land_database = preload("res://data/land_data.gd")
@onready var leader_database = preload("res://data/leader_data.gd")
@onready var token_database = preload("res://data/token_data.gd")
@onready var all_in_box = preload("res://data/all_in_box.gd")

func _ready():
	ws_manager = get_node("/root/main/ws_manager")
	var main = get_node("/root/main")
	my_player_id = main.player_uid
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	room_id = get_meta("params").room_id if has_meta("params") else ""

func _on_ws_message_received(data: Dictionary):### สร้างใหม่ update ปิดหมด
	print("📥 Received message: %s" % data)
	match data.type:
		"set_time":
			all_info_p_card = data.send_card_data
			var tbg_path = get_node("/root/main/scene_holder/game/leader_info/" +str(current_turn)+"/tbg")
			if current_turn == null:
				pass
			elif current_turn != all_info_p_card["current_turn"]:
				tbg_path.visible = false
				$Timer.stop()
			current_turn = all_info_p_card["current_turn"]
			start_turn()
		"error":
			print("❌ Error: %s" % data.error)
		"game-state":
			setup_first(data)
			
			var new_data = {"room_id": room_id}
			ws_manager.send_message("finish", new_data)
		"update_game":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			update(0)
		"update_gold":
			all_info_p_card = data.send_card_data
			update_gold()
		"update_game_gold":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			update(1)
		"chose_plus":
			all_info_p_card = data.send_card_data
			landmark()
		"update_plus":
			all_info_p_card = data.send_card_data
			update_plus()
		"update_land":
			all_info_p_card = data.send_card_data
			update_land()
			update(2)
		"chose_token":
			all_info_p_card = data.send_card_data
			token()
		"update_token":
			all_info_p_card = data.send_card_data
			update_token(0)
			update(2)
		"token_status":
			all_info_p_card = data.send_card_data
			token_status()
		"war_time":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			update(2)
			update_score_war()
		"chose_discard":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			chose_discard()
		"draw_left_right":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			draw_left_right()
		"end_game":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			end_game_show()
		"result_end_game":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			result_end_game()
		"open_deck":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			open_deck()
		"update_token_can":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			update_token_can()


func update_token_can():
	for player_key in all_info_p_card.players:
		var token_name =  all_info_p_card["players"][player_key]
		for token in player_token[player_key]:
			var t_name = token.get_meta("card_name",token)
			var high = token.get_node("highlight")
			if t_name == token_name:
				var stylebox = StyleBoxFlat.new()
				stylebox.bg_color = Color.hex(51525957)
				stylebox.corner_radius_top_left = 40
				stylebox.corner_radius_top_right = 40
				stylebox.corner_radius_bottom_left = 40
				stylebox.corner_radius_bottom_right = 40
				high.add_theme_stylebox_override("panel", stylebox)
				high.visible = true
				token.y_sort_enabled = false
		
func end_game_show():
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = true
	var parent = black_gold.get_parent()
	parent.move_child(black_gold, parent.get_child_count() - 1)
	
	var game = get_node("/root/main/scene_holder/game")
	
	var panel = preload(end_game)
	var new_panel = panel.instantiate()
	new_panel.z_index = index
	game.add_child(new_panel)
	#new_panel.position = Vector2(250,200)
	var back_button = new_panel.get_node("lobby")
	back_button.pressed.connect(func(): back_room())
	
func result_end_game():
	var end_game_panel = get_node("/root/main/scene_holder/game/end_game/VBoxContainer")
	for order in all_info_p_card["order"]:
		for player_key_no in range(all_info_p_card["order"][order].size()):
			var player_key = all_info_p_card["order"][order][player_key_no]
			
			
			var panel_player_board = preload(player_board)
			var new_panel_player_board = panel_player_board.instantiate()
			var p_socre = VBoxContainer.new()
			new_panel_player_board.name = player_key
			end_game_panel.add_child(new_panel_player_board)
			var user_name = new_panel_player_board.get_node("HBoxContainer/Panel/HBoxContainer/VBoxContainer/UsernameLabel")
			var avatar = new_panel_player_board.get_node("HBoxContainer/AvatarTextureButton")
			var order_game = new_panel_player_board.get_node("HBoxContainer/order/order")
			var title = new_panel_player_board.get_node("HBoxContainer/Panel/HBoxContainer/VBoxContainer/TitleLabel")
			var toltal = new_panel_player_board.get_node("HBoxContainer/Panel/HBoxContainer/VBoxContainer2/toltal")
			var order_nation = new_panel_player_board.get_node("HBoxContainer/Panel/HBoxContainer/VBoxContainer2/order_nation")
		
			
			
			if !all_info_p_card["players"][player_key].has("p_socre"):
				all_info_p_card["players"][player_key]["p_socre"] = {"toltal": 0}
				
				
			user_name.text = "Player:"+str(player_key).left(4)
			order_game.text = "Place:"+str(order)
			title.text = "Title:"+str(all_info_p_card["players"][player_key]["code"])
			toltal.text = "Toltal:"+str(all_info_p_card["players"][player_key]["p_socre"]["toltal"])
			order_nation.text = "SUM:"+str(all_info_p_card["players"][player_key]["score"])
			
			var texture_path = card_texture_path + str(all_info_p_card["players"][player_key]["leader"])+".png"
			avatar.texture_normal = load(texture_path)
			
						
func super_result_end_game():
	var end_game_panel = get_node("/root/main/scene_holder/game/end_game/HBoxContainer")
	for player_key in all_info_p_card.players:
		var panel_player_board = preload(player_board)
		var new_panel_player_board = panel_player_board.instantiate()
		var p = Label.new()
		var p_socre = VBoxContainer.new()
		p_socre.name = player_key
		end_game_panel.add_child(p_socre)
		p.name = "name"
		p.text = "Socre:"+str(player_key).left(4)
		p_socre.add_child(p)
		if !all_info_p_card["players"][player_key].has("p_socre"):
			all_info_p_card["players"][player_key]["p_socre"] = {"toltal": 0}
		for what_socre in all_info_p_card["players"][player_key]["p_socre"]:
			
			print("type :",what_socre+" :"+str(typeof(all_info_p_card["players"][player_key]["p_socre"][what_socre])))
			if typeof(all_info_p_card["players"][player_key]["p_socre"][what_socre]) == TYPE_FLOAT:
				var socre = Label.new()
				var value = all_info_p_card["players"][player_key]["p_socre"][what_socre]
				socre.name = what_socre
				p_socre.add_child(socre)
				socre.text = str(what_socre) + " = " + str(value)
			elif typeof(all_info_p_card["players"][player_key]["p_socre"][what_socre]) == TYPE_DICTIONARY:
				for what_name in all_info_p_card["players"][player_key]["p_socre"][what_socre]:
					if typeof(all_info_p_card["players"][player_key]["p_socre"][what_socre][what_name]) == TYPE_FLOAT:
						var socre = Label.new()
						var value = all_info_p_card["players"][player_key]["p_socre"][what_socre][what_name]
						socre.name = what_name
						p_socre.add_child(socre)
						socre.text = str(what_name) + " = " + str(value)

func back_room():
	main_node._load_scene("room", {"room_id": room_id})
	var data = {
	
	"room_id": room_id
	
	}
	ws_manager.send_message("back_room", data)
	
	
func setup_first(data): 
	all_info_p_card = data.send_card_data
	num_p = all_info_p_card.players.size() 
	for player_key in all_info_p_card.players: player_orders.append(player_key)
	if num_p == 2:
		player_deck_position = [Vector2(505, 460), Vector2(1315, 460)]
		player_penal_position = [Vector2(660,670), Vector2(660,10)]
		penal_rotation = [0,180]
		for i in range(3):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
			token_status.visible = true
		var token_status4 = get_node("/root/main/scene_holder/game/token_status4")
		token_status4.visible = false
	elif num_p == 3:
		player_deck_position = [Vector2(555, 870), Vector2(1340, 870), Vector2(875, 50)]
		player_penal_position = [Vector2(660,670), Vector2(1340,340), Vector2(5,340)]
		penal_rotation = [0,270,90]
		for i in range(4):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
			token_status.visible = true
	elif num_p == 4:
		player_deck_position = [Vector2(555, 870), Vector2(1340, 870), Vector2(1340, 45), Vector2(555, 45)]
		player_penal_position = [Vector2(660,670), Vector2(1340,340), Vector2(660,10), Vector2(5,340)]
		penal_rotation = [0,270,180,90]
		for i in range(4):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
			token_status.visible = true
	setup_decks()
	set_leader()


func set_leader():
	await get_tree().process_frame
	var leader_info = get_node("/root/main/scene_holder/game/leader_info")
	var leader_tem = preload(leader_template)
	for i in all_info_p_card["players"]:
		var new_leader_tem = leader_tem.instantiate()
		new_leader_tem.name = str(i)
		leader_info.add_child(new_leader_tem)
		var postion_ld = get_node("/root/main/scene_holder/game/" +str(i)+"/HBoxContainer/Panel5").global_position
		var postion_ld_size = get_node("/root/main/scene_holder/game/" +str(i)+"/HBoxContainer/Panel5").size
		var texture_path = card_texture_path + all_info_p_card["players"][i]["leader"] + ".png"
		new_leader_tem.global_position = postion_ld
		var leader_image = get_node("/root/main/scene_holder/game/leader_info/" +str(i)+"/leader_image")
		leader_image.texture_normal = load(texture_path)
		var name_tag = new_leader_tem.get_node("name/Label")
		name_tag.text = str(i).left(4)
		var w_index = player_orders_new.find(i)
		
		
		leader_image.set_meta("card_name",all_info_p_card["players"][i]["leader"])
		leader_image.set_meta("type","leader")
		leader_image.mouse_entered.connect(_on_player_hover.bind(leader_image))
		leader_image.mouse_exited.connect(_on_player_not_hover.bind(leader_image))
		if w_index == 1:
			if num_p == 2:
				new_leader_tem.global_position -= Vector2(0,postion_ld_size.y)
				new_leader_tem.global_position -= Vector2(postion_ld_size.x,0)
			else:
				new_leader_tem.global_position -= Vector2(0,postion_ld_size.y)
		elif w_index == 2:
			if num_p == 3:
				new_leader_tem.global_position -= Vector2(postion_ld_size.x,0)
			elif num_p == 4:
				new_leader_tem.global_position -= Vector2(0,postion_ld_size.y)
				new_leader_tem.global_position -= Vector2(postion_ld_size.x,0)
		elif w_index == 3:
			new_leader_tem.global_position -= Vector2(postion_ld_size.x,0)


func setup_decks():
	var game = get_node("/root/main/scene_holder/game")
	var count_deck_bg = preload(count_deck)
	var moew_c = preload(moew_click)
	center_token["central_token"] = {}
	create_card_buttons(str(0), central_deck_position,0,0)
	var new_count_deck_bg = count_deck_bg.instantiate()
	var new_moew_c = moew_c.instantiate()
	new_moew_c.name = "moew_click"
	new_count_deck_bg.name = str("count_"+str(str(0)))
	game.add_child(new_count_deck_bg)
	game.add_child(new_moew_c)
	var new_central_deck_position = central_deck_position
	new_central_deck_position -= Vector2(25,25)
	new_count_deck_bg.position = new_central_deck_position
	new_central_deck_position += Vector2(0,159)
	new_moew_c.position = new_central_deck_position
	new_moew_c.pressed.connect(func(): _on_player_moew_pressed())
	new_moew_c.visible = true
	new_moew_c.disabled = true
	var new_count_deck = new_count_deck_bg.get_node("count")
	new_count_deck.text = str(int(all_info_p_card["count_cen"]))
	
	for i in range(4):
		create_token_buttons(i+1,0)
	
	var position_token = get_node("/root/main/scene_holder/game/token_location").global_position
	new_count_deck_bg = count_deck_bg.instantiate()
	new_count_deck_bg.name = str("count_token")
	game.add_child(new_count_deck_bg)
	position_token -= Vector2(20,20)
	new_count_deck_bg.position = position_token
	new_count_deck = new_count_deck_bg.get_node("count")
	new_count_deck.text = str(int(all_info_p_card["count_token"]))
	
	var my_index = player_orders.find(my_player_id)
	if my_index == -1:
		print("Error: My player ID not found in player_orders!")
		return 
	for i in range(num_p):  
		var next_index = (my_index + i) % num_p  # หา index ของผู้เล่นถัดไป
		var next_player_id = player_orders[next_index]  # ดึง player_id ของผู้เล่นถัดไป
		player_hand[next_player_id] = {
			"asset": {},
			"science": {},
			"militaly": {},
			"score": {}
			}
		player_discard[next_player_id] = {}
		player_land[next_player_id] = {}
		player_token[next_player_id] = []
		player_warScore[next_player_id] = 0
		no_curet[next_player_id] = 1
		player_orders_new.append(next_player_id)
		create_card_buttons(next_player_id, player_deck_position[i],0,0) # สร้างการ์ดในตำแหน่งที่เหมาะสม
		create_p_panel(next_player_id,player_penal_position[i],penal_rotation[i])
		
		
		
		new_count_deck_bg = count_deck_bg.instantiate()
		new_count_deck_bg.name = str("count_"+str(next_player_id))
		game.add_child(new_count_deck_bg)
		
		var new_player_deck_position = player_deck_position[i]
		new_player_deck_position -= Vector2(25,25)
		new_count_deck_bg.position = new_player_deck_position
		
		new_count_deck = new_count_deck_bg.get_node("count")
		new_count_deck.text = str(int(all_info_p_card["players"][next_player_id]["count_deck"]))
		


func start_turn():
	var p_turn = all_info_p_card["current_turn"]
	print("heyeyeye: ",p_turn)
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true#แผ่นใส
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	var moew_c = get_node("/root/main/scene_holder/game/moew_click")
	if p_turn == my_player_id:
		print("moew_can: ",moew_can)
		
		if moew_can == "can":
			moew_c.disabled = false
		else:
			moew_c.disabled = true
		#black_gold.visible = false
	else:
		moew_c.disabled = true
	for player_key in player_orders_new:
		if player_token.has(player_key):
			if turn_old != p_turn:
				for token in player_token[player_key]:
						var t_name = token.get_meta("card_name",token)
						var high = token.get_node("highlight")
						
						high.visible = false
	turn_old = p_turn
	time_count = all_info_p_card["time_set"]
	$Timer.start()


func create_token_buttons(i,staus):
	var peer_id
	var texture_path
	var texture_path1
	var O_index
	var token_name
	var position_token
	#var token_button = TextureButton.new()
	var token = preload(card_token)
	#var card_button = TextureButton.new()
	
	
	var token_button = token.instantiate()
	position_token = get_node("/root/main/scene_holder/game/token_location").global_position
	if staus == 0:
		token_name = all_info_p_card["show_central_token"][i-1]
	elif staus == 1:
		if all_info_p_card["show_central_token"].size() != 4:
			center_token["central_token"].erase(4)
			return
		token_name = all_info_p_card["show_central_token"][i-1]
	print("token_name:",token_name)
	texture_path = card_texture_path + "token/back_token.png"
	
	token_button.texture_normal = load(texture_path)
	#var type = card_database.CARDS[card_name][1]
	#var value = card_database.CARDS[card_name][0]
	token_button.set_meta("card_name",token_name)
	token_button.set_meta("owner",0)
	token_button.set_meta("type","token")
	token_button.set_meta("Stage",i)
	token_button.name = str(i)
	token_button.pressed.connect(func(): _on_player_deck_pressed(token_button))

	$cards.add_child(token_button)
	token_button.position = position_token
	center_token["central_token"][i] = token_button
	print("adassddd:",center_token["central_token"])
	if staus == 0:
		token_button.disabled = true
	elif staus == 1:
		for token_no in range(center_token["central_token"].size()):
			token_button = center_token["central_token"][token_no+1]
			token_button.disabled = true
	for j in range(center_token["central_token"].size() - 1):
		
		var new_position_token = position_token
		new_position_token += Vector2(100+(100*j),0)
		token_button = center_token["central_token"][j+1]
		token_name = token_button.get_meta("card_name",token_button)
		texture_path1 = card_texture_path + "token/" + token_name + ".png"
		var tween = create_tween()
		tween.tween_property(token_button, "global_position", new_position_token, 0.5)
		var tween2 = create_tween()
		tween2.tween_property(token_button, "scale", Vector2(0,1), 0.2)
		tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path1))
		token_button.mouse_entered.connect(_on_player_hover.bind(token_button))
		token_button.mouse_exited.connect(_on_player_not_hover.bind(token_button))
		


func create_card_buttons_land_mark(p_id,card_name,position_card,rotation_i,foor,status,leader):
	var texture_path
	var O_index
	var wird = 100
	var position_card_own
	var card_button = TextureButton.new()
	index = index + 1
	
	card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
	if status == "can":
		texture_path = card_texture_path + "landmark/" +leader + "/" +foor + "/" +card_name + ".png"
		card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
		card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	else:
		texture_path = card_texture_path + "landmark/" +leader + "/" +foor + "/" +card_name + "_disable.png"
		card_button.disabled = true
		
	if p_id == my_player_id:
		position_card_own = get_node("/root/main/scene_holder/game/" +str(p_id)+"/land/ScrollContainer/land/"+str(foor))
		count_glod = (count_glod + 1)%4
		position_card_own.add_child(card_button)
	else:
		card_button.position = position_card
		$cards.add_child(card_button)
	card_button.texture_normal = load(texture_path)
	card_button.set_meta("card_name",card_name)
	card_button.set_meta("owner",p_id)
	card_button.set_meta("type","land")
	card_button.set_meta("value",0)
	card_button.set_meta("Stage",foor)
	card_button.name = str(str(p_id)+"_land_"+str(card_name))
	card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	card_button.rotation_degrees = rotation_i
	card_button.z_index = index
	
	


func create_card_buttons_gold(p_id,O_id,card_name, node_gold,rotation_i,i):
	var texture_path
	var O_index
	var wird = 100
	var card_button = TextureButton.new()
	index = index + 1
	texture_path = card_texture_path + card_name + ".png"
	count_glod = count_glod + 1
	card_button.texture_normal = load(texture_path)
	var type = card_database.CARDS[card_name][1]
	var value = card_database.CARDS[card_name][0]
	print("name:",card_name)
	print("value:",value)
	print("count_glod:",count_glod)
	card_button.set_meta("card_name",card_name)
	card_button.set_meta("owner",O_id)
	card_button.set_meta("type",type)
	card_button.set_meta("value",value)
	card_button.set_meta("Stage",i+1)
	card_button.name = str(str(p_id)+"_gold_"+str(i+1))
	card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
	card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
	card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
	card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	card_button.rotation_degrees = rotation_i
	card_button.z_index = index
	node_gold.add_child(card_button)
	card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))

func create_card_buttons(p_id, position_card,status,rotation_i):
	var texture_path
	var O_index
	var card_name
	
	
	if status == 1:
		return
	var card = preload(card_scenes)
	#var card_button = TextureButton.new()
	
	
	var card_button = card.instantiate()
		
	if status == 2:
		if int(p_id) == 0:
			card_name = all_info_p_card["old_central_deck"]
			texture_path = card_texture_path + "black_card.png"
			#texture_path = card_texture_path + card_name + ".png"
		else:
			card_name = all_info_p_card["players"][p_id]["old_deck"]
			texture_path = card_texture_path + card_name + ".png"
			O_index = player_orders_new.find(p_id)
			card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
			card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	else:
		if int(p_id) == 0:
			card_name = all_info_p_card["show_central_deck"]
			texture_path = card_texture_path + "black_card.png"
			#texture_path = card_texture_path + card_name + ".png"
		else:
			card_name = all_info_p_card["players"][p_id]["deck"]
			texture_path = card_texture_path + card_name + ".png"
			O_index = player_orders_new.find(p_id)
			card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
			card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	card_button.texture_normal = load(texture_path)
	var type = card_database.CARDS[card_name][1]
	print("name:",card_name)
	card_button.set_meta("card_name",card_name)
	card_button.set_meta("owner",p_id)
	card_button.set_meta("type",type)

	card_button.name = str(p_id)
	if num_p == 3:
		if O_index == 2:
			print("not")
		else:
			card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
	elif  num_p == 4:
		if O_index == 2:
			print("not")
		elif O_index == 3:
			print("not")
		else:
			card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
	else:
		card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
	card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
	card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
	card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
	card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	card_button.position = position_card
	card_button.rotation_degrees = rotation_i
	card_button.disabled = true
	
	
	$cards.add_child(card_button)


func create_p_panel(next_player_id,penal_position,rotation_i):
	var panel = preload(player_panel_path)
	var new_panel = panel.instantiate()
	new_panel.position = penal_position
	new_panel.rotation_degrees = rotation_i
	new_panel.set_meta("owner",next_player_id)
	new_panel.name = str(next_player_id)
	var box = new_panel.get_node("HBoxContainer2/Panel5/box")
	box.toggled.connect(_on_player_pressed_box.bind(next_player_id))
	add_child(new_panel)



func chard_gold(peer_id,O_id):
	pass


func update_plus():
	var player_key = str(all_info_p_card["players"])
	var leader = str(all_info_p_card["central_lands"].keys()[0])
	var land_mark = all_info_p_card["central_lands"][leader]
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	var posi_land_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold").global_position
	var land_new = get_node("/root/main/scene_holder/game/" +str(player_key))
	
	if player_key == my_player_id:
		var card_button = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+str("_plus"))
		var panel = preload(player_land_panel_path)
		var new_panel = panel.instantiate()
		#new_panel.position = penal_position
		#new_panel.rotation_degrees = rotation_i
		new_panel.set_meta("owner",player_key)
		#new_panel.name = str(next_player_id)
		land_new.add_child(new_panel)
		new_panel.z_index = index
		new_panel.visible = true
		count_glod = 0
		hight_gold_count = 0
		for land_name in all_info_p_card["show_central_lands"]["down"]:
			if land_name in land_mark:
				print("down:",land_name)
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,"down","can",leader)
			else:
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,"down","not",leader)
		for land_name in all_info_p_card["show_central_lands"]["mid"]:
			if land_name in land_mark:
				print("mid:",land_name)
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,"mid","can",leader)
			else:
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,"mid","not",leader)
		for land_name in all_info_p_card["show_central_lands"]["up"]:
			if land_name in land_mark:
				print("up:",land_name)
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,"up","can",leader)
			else:
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,"up","not",leader)
		no_finit = 5
		notdraw = 0
		card_button.queue_free()


func update_land():
	var player_key = all_info_p_card["players"].keys()[0]
	var leader = all_info_p_card["players"][player_key]["land"].keys()[0]
	var foor = all_info_p_card["players"][player_key]["land"][leader].keys()[0]
	var card_name = all_info_p_card["players"][player_key]["land"][leader][foor]
	
	
	var card_button
	var postion_ld_size = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).size
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	if player_key == my_player_id:
		card_button = get_node("/root/main/scene_holder/game/" +str(player_key)+"/land/ScrollContainer/land/"+str(foor)+"/"+str(player_key)+"_land_"+str(card_name))
		var spawn_posi = card_button.global_position
		card_button.get_parent().remove_child(card_button)
		$cards.add_child(card_button)
		card_button.position = spawn_posi
		var cname = card_button.get_meta("card_name",card_button)
		var land_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/land")
		player_land[player_key][player_land[player_key].size() + 1] = card_button
		var w_index = player_orders_new.find(player_key)
		var deck_posi
		posi += Vector2(5,5)
		
		var O_index = player_orders_new.find(player_key)
		deck_posi = player_deck_position[O_index]
			
		var tween = create_tween()
		tween.tween_property(card_button, "global_position", posi, 0.5)
		
		land_new.queue_free()
		
		card_button.disabled = true
		
		card_button.z_index = index
		#print(player_hand[peer_id])
		#print(card_button.z_index)
		#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
		#black_gold.visible = false
		land_new.visible = false
		player_turn_num += 1
		no_finit = 1
	else:
		
		var w_index = player_orders_new.find(player_key)
		
		if w_index == 1:
			if num_p == 2:
				posi -= Vector2(0,postion_ld_size.y - 5)
				posi -= Vector2(postion_ld_size.x - 5,0)
			else:
				posi -= Vector2(0,postion_ld_size.y - 5)
				posi += Vector2(5,0)
		elif w_index == 2:
			if num_p == 3:
				posi -= Vector2(postion_ld_size.x - 5,0)
				posi += Vector2(0,5)
			elif num_p == 4:
				posi -= Vector2(0,postion_ld_size.y - 5)
				posi -= Vector2(postion_ld_size.x - 5,0)
		elif w_index == 3:
			posi -= Vector2(postion_ld_size.x - 5,0)
			posi += Vector2(0,5)
			
		count_glod = 0
		hight_gold_count = 0
		create_card_buttons_land_mark(player_key,card_name,posi,0,foor,"can",leader,)
		card_button = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+"_land_"+str(card_name))
		card_button.disabled = true
		player_land[player_key][player_land[player_key].size() + 1] = card_button
		
		
		var tween = create_tween()
		tween.tween_property(card_button, "global_position", posi, 0.5)
		
		

		#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
		#black_gold.visible = false
		player_turn_num += 1
		no_finit = 1
	card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
	card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	update(0)


func update_gold():
	var card_button
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	
	for player_key in all_info_p_card.players:
		
		if all_info_p_card["players"][player_key].has("player_hand"):
			for playerHands_type in all_info_p_card["players"][player_key]["player_hand"]:
				var playerHands_type_key = all_info_p_card["players"][player_key]["player_hand"][playerHands_type] #ใหม่
				var player_hand_key = player_hand[player_key]["%s"%playerHands_type] #เก่า
				for card_in_hand_no in playerHands_type_key:
					var card_in_hand = playerHands_type_key[card_in_hand_no].keys()
					var form = playerHands_type_key[card_in_hand_no][card_in_hand[0]][0]
					
					if card_in_hand_no not in player_hand_key.keys():
						var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel3").global_position
						var posi_gold_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold").global_position
						var gold_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold")
						card_button = get_node("/root/main/scene_holder/game/cards/"+str(form))
						card_button.name = str(form) +"_gold"
						posi -= Vector2(0,300)
						var w_index = player_orders_new.find(player_key)
						if w_index == 1:
							posi += Vector2(0,300)
							if num_p == 2:
								posi += Vector2(0,300)
								
							else:
								posi -= Vector2(300,0)
						elif w_index == 2:
							posi += Vector2(0,300)
							if num_p == 3:
								posi += Vector2(300,0)
							elif num_p == 4:
								posi += Vector2(0,300)
								
						elif w_index == 3:
							posi += Vector2(0,300)
							posi += Vector2(300,0)
						var tween = create_tween()
						tween.tween_property(card_button, "global_position", posi, 0.5)  # 0.5 วินาที
						var gold_panel = get_node("/root/main/scene_holder/game/" +str(player_key))
						
						var name = card_button.get_meta("card_name",card_button)
						index = index+1
						print("1posi:",posi)
						if form == str(0):
							var tween2 = create_tween()
							var texture_path = card_texture_path + name + ".png"
							tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
							tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
						
						if player_key == my_player_id:
							var panel = preload(player_gold_panel_path)
							var new_panel = panel.instantiate()
							new_panel.set_meta("owner",player_key)
							gold_panel.add_child(new_panel)
							new_panel.z_index = index
							new_panel.visible = true
							count_glod = 0
							hight_gold_count = 0
							var card_name
							if card_button.get_meta("card_name",card_button) == "science_gold":
								card_name = science_gold_var
							elif card_button.get_meta("card_name",card_button) == "asset_gold":
								card_name = asset_gold_var
							for i in range(card_name.size()):
								var card_name_name = card_name[i]
								create_card_buttons_gold(player_key,form,card_name_name,gold_panel.get_node("golden/HBoxContainer"),0,i)
							no_finit = 2
						else:
							card_button.disabled = true
						card_button.rotation_degrees = penal_rotation[w_index]
						card_button.z_index = index
						
						
						
						if form == str(0):
							if not all_info_p_card.has("show_central_deck"):
								pass
							else:
								if typeof(all_info_p_card["show_central_deck"]) == TYPE_STRING:
									await create_card_buttons(form, central_deck_position,0,0)
								else:
									if all_info_p_card["show_central_deck"] == []:
										await create_card_buttons(form, central_deck_position,1,0)
									else:
										await create_card_buttons(form, central_deck_position,0,0)
						else:
							
							var deck_posi
							
							var O_index = player_orders_new.find(form)
							deck_posi = player_deck_position[O_index]
							if not all_info_p_card["players"][form].has("deck"):
								pass
							else:
								if typeof(all_info_p_card["players"][form]["deck"]) == TYPE_STRING:
									await create_card_buttons(form, deck_posi,0,0)
								else:
									if all_info_p_card["players"][form]["deck"] == []:
										await create_card_buttons(form, deck_posi,1,0)
									else:
										await create_card_buttons(form, deck_posi,0,0)
											
											


func update(Stage):

	var O_index
	var deck_posi
	var card_button
	for player_key in all_info_p_card.players:
		if Stage == 2:
			if player_key != str(0):
				if not all_info_p_card["players"][player_key].has("player_hand"):
					all_info_p_card["players"][player_key]["player_hand"] = {}
		if all_info_p_card["players"][player_key].has("player_hand"):
			for playerHands_type in player_hand[player_key]:
				var playerHands_type_key
				if player_hand[player_key]["%s"%playerHands_type] != {}:
					if all_info_p_card["players"][player_key]["player_hand"].has(playerHands_type):
						playerHands_type_key = all_info_p_card["players"][player_key]["player_hand"][playerHands_type] #ใหม่
					else:
						playerHands_type_key = {}
					var player_hand_key = player_hand[player_key]["%s"%playerHands_type] #เก่า
					print("❌❌❌❌❌", playerHands_type)
					#ตรวจเก่าในใหม่
					for no_card in player_hand_key.keys():
						print("❌❌❌", no_card)
						print("❌❌❌❌", player_hand_key)
						var name_card = player_hand_key[no_card].get_meta("card_name")
						#var name_card = player_hand[player_key]["%s"%playerHands_type][n_card].get_meta("card_name")
						
						if no_card not in playerHands_type_key:
							#var card_in_hand = playerHands_type_key[no_card].keys()
							#var form = playerHands_type_key[no_card][card_in_hand[0]]
							var card_dis = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+"_"+str(no_card))
							print("❌", no_card)
							out_hand(player_key,player_key,no_card)
						else:
							var name_card_old = player_hand_key[no_card].get_meta("card_name")
							player_hand_key[no_card].set_meta("left",all_info_p_card["players"][player_key]["player_hand"][playerHands_type][no_card][name_card_old][1])
			for playerHands_type in all_info_p_card["players"][player_key]["player_hand"]:
				var playerHands_type_key = all_info_p_card["players"][player_key]["player_hand"][playerHands_type] #ใหม่
				var player_hand_key = player_hand[player_key]["%s"%playerHands_type] #เก่า
				#ตรวจใหม่ในเก่า
				for card_in_hand_no in playerHands_type_key:
					#var numcard = playerHands_type_key[card_in_hand_no]
					var card_in_hand = playerHands_type_key[card_in_hand_no].keys()
					var form = playerHands_type_key[card_in_hand_no][card_in_hand[0]][0]
					
					if card_in_hand_no not in player_hand_key.keys():
						if Stage == 1:
							card_button = get_node("/root/main/scene_holder/game/cards/"+str(form)+"_gold")
						else:
							card_button = get_node("/root/main/scene_holder/game/cards/"+str(form))
						
						if card_button == null:
							card_button = TextureButton.new()
							var type = card_database.CARDS[card_in_hand[0]][1]
							
							card_button.set_meta("card_name",card_in_hand[0])
							card_button.set_meta("owner",form)
							card_button.set_meta("type",type)
							await $cards.add_child(card_button)
							var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel3").global_position
							posi -= Vector2(0,200)
							card_button.position = posi
						player_hand[player_key]["%s"%playerHands_type][card_in_hand_no] = card_button
						card_button.name = str(str(player_key)+"_"+str(card_in_hand_no))
						card_button.set_meta("no_card",card_in_hand_no)
						print("❌", player_hand[player_key])
						print("❌❌❌:stage:", Stage)
						if Stage == 1:
							if player_key == my_player_id:
								var gold_node = get_node("/root/main/scene_holder/game/"+str(player_key)+"/golden")
								gold_node.queue_free()
							var tween2 = create_tween()
							var texture_path = card_texture_path + card_in_hand[0] + ".png"
							tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
							tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
							#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
							#black_gold.visible = false
							card_button.set_meta("card_name",card_in_hand[0])
							
						var high = card_button.get_node("highlight")
						high.visible = false
						var name_card_old = card_button.get_meta("card_name")
						card_button.set_meta("left",all_info_p_card["players"][player_key]["player_hand"][playerHands_type][card_in_hand_no][name_card_old][1])
						update_hand(player_key,form,card_button)
						O_index = player_orders_new.find(form)
						deck_posi = player_deck_position[O_index]
						if (Stage != 2 and Stage != 1):
							if form == str(0):
								if typeof(all_info_p_card["show_central_deck"]) == TYPE_STRING:
									create_card_buttons(form, central_deck_position,0,0)
								else:
									if all_info_p_card["show_central_deck"] == []:
										create_card_buttons(form, central_deck_position,1,0)
									else:
										create_card_buttons(form, central_deck_position,0,0)
							else:
								if not all_info_p_card["players"][form].has("deck"):
									pass
								else:
									if typeof(all_info_p_card["players"][form]["deck"]) == TYPE_STRING:
										create_card_buttons(form, deck_posi,0,0)
									else:
										if all_info_p_card["players"][form]["deck"] == []:
											create_card_buttons(form, deck_posi,1,0)
										else:
											create_card_buttons(form, deck_posi,0,0)
		if all_info_p_card.has("count_cen"):
			var new_count_deck = get_node("/root/main/scene_holder/game/count_0/count")
			new_count_deck.text = str(int(all_info_p_card["count_cen"]))
		if all_info_p_card["players"][player_key].has("count_deck"):
			var new_count_deck = get_node("/root/main/scene_holder/game/count_"+str(player_key)+"/count")
			new_count_deck.text = str(int(all_info_p_card["players"][player_key]["count_deck"]))
		if all_info_p_card.has("moew"):
			var moew
			var moew_c = get_node("/root/main/scene_holder/game/moew_click")
			for player in player_orders_new:
				if all_info_p_card["moew"] == player:
					moew = get_node("/root/main/scene_holder/game/leader_info/" +str(player)+"/moew")
					moew.visible = true
					var card_cen = get_node("/root/main/scene_holder/game/cards/0")
					print("heyeyeye: ",my_player_id)
					
					if card_cen != null: 
						
						if player == my_player_id:
							print("❌❌❌heyeyeye: ",player)
							moew_can = "can"
							
					
				else:
					moew = get_node("/root/main/scene_holder/game/leader_info/" +str(player)+"/moew")
					moew.visible = false
					
					var card_cen = get_node("/root/main/scene_holder/game/cards/0")
					if card_cen != null:
						var texture_path = card_texture_path + "black_card.png"
						card_cen.texture_normal = load(texture_path)
					if player == my_player_id:
						moew_can = "not"
				print("❌❌❌❌heyeyeye: ",player)
				print("❌❌❌❌❌heyeyeye: ",moew_can)
				
	var card_cen = get_node("/root/main/scene_holder/game/cards/"+str(0))
	if card_cen != null:
		var highlight = card_cen.get_node("highlight")
		card_cen.disabled = true
		highlight.visible = false
	
	for no_p in player_orders_new:
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
		
		if card_cen != null:
			var highlight = card_cen.get_node("highlight")
			card_cen.disabled = true
			highlight.visible = false

func open_deck():
	var player_key = all_info_p_card["players"]
	print("❌❌❌❌p:",player_key)
	if player_key == my_player_id:
		var card_cen = get_node("/root/main/scene_holder/game/cards/"+str(0))
		print("❌❌❌❌key")
		if card_cen != null:
			print("❌❌❌❌open")
			var highlight = card_cen.get_node("highlight")
			card_cen.disabled = false
			highlight.visible = true
		var w_index = player_orders_new.find(player_key)
		var next_player = (w_index + 1) % num_p
		
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(player_key))
		
		if card_cen != null:
			var highlight = card_cen.get_node("highlight")
			card_cen.disabled = false
			highlight.visible = true
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(player_orders_new[next_player]))
		
		if card_cen != null:
			var highlight = card_cen.get_node("highlight")
			card_cen.disabled = false
			highlight.visible = true

func token_status():
	var token_status
	var texture_path
	if all_info_p_card["token_status"] != 0: 
		for i in range(all_info_p_card["token_status"]):
			var token_status_num = i + 1
			token_status = get_node("/root/main/scene_holder/game/token_status"+str(token_status_num))
			if token_status.get_meta("status",token_status) == "bird":
				var tween2 = create_tween()
				texture_path = card_texture_path + "token/war" + ".png"
				tween2.tween_property(token_status, "scale", Vector2(0,1), 0.1)
				tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_status,texture_path))
				token_status.set_meta("status","war")
				token_num = token_num + 1
	elif all_info_p_card["token_status"] == 0 && token_num != 0:
		for token_no in range(token_num	):
			var tween3 = create_tween()
			token_status = get_node("/root/main/scene_holder/game/token_status"+str(token_no + 1))
			texture_path = card_texture_path + "token/peace" + ".png"
			tween3.tween_property(token_status, "scale", Vector2(0,1), 0.1)
			tween3.connect("finished", Callable(self, "_on_tween_finished").bind(token_status,texture_path))
			token_status.set_meta("status","bird")
			token_num = 0

func update_score_war():
	$war_animation.visible = true
	$war_animation.play("war_time")
	$war_animation/war_music.play()
	await $war_animation.animation_finished
	$war_animation.visible = false
	for player_key in all_info_p_card.players:
		
		if all_info_p_card["players"][player_key].has("player_warScore"):
			var score = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score")
			var num = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score/num")
			#score.visible = true
			num.visible = true
			
			num = num.get_node("Label")
			num.text = str(all_info_p_card["players"][player_key]["player_warScore"])




func chose_discard():
	var player_key = all_info_p_card
	var card_cen = get_node("/root/main/scene_holder/game/cards/"+str(0))
	if card_cen != null:
			card_cen.disabled = true
	
	for no_p in player_orders_new:
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
		if card_cen != null:
			card_cen.disabled = true
	if player_key == my_player_id:
		for type in player_hand[player_key]:
			for card_no in player_hand[player_key][type]:
				var card_button = player_hand[player_key][type][card_no]
				var high = card_button.get_node("highlight")
				high.visible = true
				card_button.disabled = false
				
func draw_left_right():
	
	var card_cen = get_node("/root/main/scene_holder/game/cards/"+str(0))
	if card_cen != null:
			card_cen.disabled = true
	
	for no_p in player_orders_new:
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
		if card_cen != null:
			card_cen.disabled = true
	for player_key in all_info_p_card["players"]:
		if player_key == my_player_id:
			var no = all_info_p_card["players"][player_key]
			out_hand(player_key,player_key,no)
			for type in player_hand[player_key]:
				for card_no in player_hand[player_key][type]:
					var card_button = player_hand[player_key][type][card_no]
					var high = card_button.get_node("highlight")
					high.visible = false
					card_button.disabled = true
		var w_index = player_orders_new.find(player_key)
		var next_player = (w_index + 1) % num_p
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(player_key))
		if card_cen != null:
			var high = card_cen.get_node("highlight")
			high.visible = true
			card_cen.disabled = false
		card_cen = get_node("/root/main/scene_holder/game/cards/"+str(player_orders_new[next_player]))
		if card_cen != null:
			var high = card_cen.get_node("highlight")
			high.visible = true
			card_cen.disabled = false
		
func token():
	var player_key = all_info_p_card.players
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	if player_key == my_player_id:
		for i in center_token["central_token"]:
			var token_button = get_node("/root/main/scene_holder/game/cards/"+str(i))
			var high = token_button.get_node("highlight")
			var parent2 = token_button.get_parent()
			parent2.move_child(token_button, parent2.get_child_count() - 1)
			token_button.disabled = false
			high.visible = true
		no_finit = 3


func landmark():
	var player_key = all_info_p_card.players
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	var texture_path
	var wird = 100
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	posi += Vector2(5,5)
	if player_key == my_player_id:
		var card_button = TextureButton.new()
		$cards.add_child(card_button)
		card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
		index = index + 1
		texture_path = card_texture_path + "landmark/build_hammer" + ".png"
		card_button.texture_normal = load(texture_path)
		card_button.set_meta("card_name","plus")
		card_button.set_meta("owner",player_key)
		card_button.set_meta("type","plus")
		card_button.set_meta("value",0)
		card_button.set_meta("no",0)
		card_button.name = str(str(player_key)+"_plus")
		#card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
		#card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
		#card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
		card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		card_button.position = posi
		card_button.z_index = index
		no_finit = 4
	else:
		no_finit = 0



func update_hand(peer_id,O_id,card_button):
	var high_max = 100
	var max = 50
	var min = 1
	var hight = 50
	var type = card_button.get_meta("type")
	var key = player_hand[peer_id]["%s"%type].keys()
	var name = card_button.get_meta("card_name",card_button)
	card_button.disabled = true
	var posi = get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/"+str(type)).global_position
	var w_index = player_orders_new.find(peer_id)
	if key.size() * max > high_max:
		hight = min(max, high_max / (key.size() - 1))
	for i in range(key.size()):
		var j = key[i]
		var posi_O = posi
		
		if w_index == 0:
			posi_O.y += hight*i
			posi_O += Vector2(5,0)
			posi_O -= Vector2(0,-5)
		elif w_index == 1:
			if num_p == 2:
				posi_O.y -= hight*i
				posi_O += Vector2(-5,0)
				posi_O -= Vector2(0,+5)
			else:
				posi_O.x += hight*i
				posi_O += Vector2(+5,0)
				posi_O -= Vector2(0,+5)
		elif w_index == 2:
			if num_p == 3:
				posi_O.x -= hight*i
				posi_O += Vector2(-5,0)
				posi_O -= Vector2(0,-5)
			elif num_p == 4:
				posi_O.y -= hight*i
				posi_O += Vector2(-5,0)
				posi_O -= Vector2(0,+5)
		elif w_index == 3:
			posi_O.x -= hight*i
			posi_O += Vector2(-5,0)
			posi_O -= Vector2(0,-5)
		var tween = create_tween()
		index = index+1
		player_hand[peer_id]["%s"%type][j].z_index = index
		player_hand[peer_id]["%s"%type][j].rotation_degrees = penal_rotation[w_index]
		tween.tween_property(player_hand[peer_id]["%s"%type][j], "global_position", posi_O, 0.5)  # 0.5 วินาที
		
		
	
	if O_id == str(0):
		var tween2 = create_tween()
		var texture_path = card_texture_path + name + ".png"
		tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
		tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
		
	print("❌❌❌:dis:", old_discard.size())
	if old_discard.size() > 0:
		var new_old_discard = old_discard.duplicate()
		
		if new_old_discard.size() == 1:
			new_old_discard[0].mouse_entered.disconnect(_on_player_hover)
			new_old_discard[0].mouse_exited.disconnect(_on_player_not_hover)
		for card in range(new_old_discard.size()-1):
			print("❌❌❌:new_old_discard:", new_old_discard)
			new_old_discard[card+1].mouse_entered.disconnect(_on_player_hover)
			new_old_discard[card+1].mouse_exited.disconnect(_on_player_not_hover)
			old_discard.erase(new_old_discard[card])
			new_old_discard[card].queue_free()
	if card_button not in old_discard:
		card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
		card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	print("❌❌❌:disf:", old_discard)


func update_token(state):
	var token_button
	var player_key = all_info_p_card["players"].keys()[1]
	var no = int(all_info_p_card["players"][player_key]["token"])
	
	if all_info_p_card.has("count_token"):
			var new_count_deck = get_node("/root/main/scene_holder/game/count_token/count")
			new_count_deck.text = str(int(all_info_p_card["count_token"]))
	
	
	if center_token["central_token"].size() < 3:
		var token_key = center_token["central_token"].keys()
		token_button = center_token["central_token"][token_key[no - 1]]
	else:
		token_button = center_token["central_token"][no]
	center_token["central_token"].erase(no)
	player_token[player_key].append(token_button)
	
	token_button.name = str(player_key)+"_token_"+str(player_token[player_key].size())
	var token_name = token_button.get_meta("card_name",token_button)
	var high_max = 100
	var max = 50
	var min = 1
	var hight = 50
	var type = token_button.get_meta("type",token_button)
	var key = player_token[player_key].size()
	
	#card_button.disabled = true
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/token").global_position
	
	var w_index = player_orders_new.find(player_key)
	token_button.rotation_degrees = penal_rotation[w_index]
	if key * max > high_max:
		hight = min(max, high_max / (key - 1))
	for i in range(key):
		var j = i
		var posi_O = posi
		
		if w_index == 0:
			posi_O.y += hight*i
		elif w_index == 1:
			if num_p == 2:
				posi_O.y -= hight*i
			else:
				posi_O.x += hight*i
		elif w_index == 2:
			if num_p == 3:
				posi_O.x -= hight*i
			elif num_p == 4:
				posi_O.y -= hight*i
		elif w_index == 3:
			posi_O.x -= hight*i
		#print("ss1:",i)
		#print("sssdd:",hight)
		#print("ss:",posi_O)
		var tween = create_tween()
		tween.tween_property(player_token[player_key][j], "global_position", posi_O, 0.5)  # 0.5 วินาที
		if no == 4:
			token_name = token_button.get_meta("card_name",token_button)
			
			var tween2 = create_tween()
			var texture_path = card_texture_path + "token/" + token_name + ".png"
			tween2.tween_property(token_button, "scale", Vector2(0,1), 0.1)
			tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path))
			token_button.mouse_entered.connect(_on_player_hover.bind(token_button))
			token_button.mouse_exited.connect(_on_player_not_hover.bind(token_button))
		index = index+1
	var high = token_button.get_node("highlight")
	token_button.disabled = true
	high.visible = false
	token_button.visible = false
	if state == 1:
		for token_no in center_token["central_token"]:
			token_button = center_token["central_token"][token_no]
			token_button.disabled = true
	else:
		var position_token = get_node("/root/main/scene_holder/game/token_location").global_position
		if center_token["central_token"].has(4):
			for no_token in range(4 - no):
				token_button = center_token["central_token"][no_token + no + 1]
				
				token_name = token_button.get_meta("card_name",token_button)
				center_token["central_token"][no_token + no] = token_button
				token_button.name = str(no_token + no)
				token_button.set_meta("Stage",no_token + no)
				
			
			var tween2 = create_tween()
			var texture_path = card_texture_path + "token/" + token_name + ".png"
			tween2.tween_property(token_button, "scale", Vector2(0,1), 0.1)
			tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path))
			for j in range(center_token["central_token"].size() - 1):
				var new_position_token = position_token
				new_position_token += Vector2(100+(100*j),0)
				token_button = center_token["central_token"][j+1]
				
				var tween = create_tween()
				tween.tween_property(token_button, "global_position", new_position_token, 0.5)
			
			create_token_buttons(4,1)
		else:
			create_token_buttons(no,1)
		for j in range(center_token["central_token"].size()):
			token_button = center_token["central_token"][j+1]
			high = token_button.get_node("highlight")
			token_button.disabled = true
			high.visible = false
		
	player_turn_num += 1
	no_finit = 1
	#if O_id == 0:
		#var tween2 = create_tween()
		#var texture_path = card_texture_path + name + ".png"
		#tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
		#tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = false


func out_hand(peer_id,O_id,no):
	#print("sssssss:",player_hand)
	
	var discard_slot
	var card_button
	card_button = get_node("/root/main/scene_holder/game/cards/"+str(peer_id)+"_"+str(no))
	var high = card_button.get_node("highlight")
	high.visible = false
	card_button.disabled = true
	old_discard.append(card_button)
	var type = card_button.get_meta("type")
	var posi = get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/"+str(type)).global_position
	discard_slot = get_node("/root/main/scene_holder/game/discard_slot").global_position
	
	var tween = create_tween()
	card_button.rotation_degrees = 0
	tween.tween_property(card_button, "global_position", discard_slot, 0.5)  # 0.5 วินาที
	
	print("aaaa:",card_button)
	card_button.z_index = index
	player_hand[peer_id]["%s"%type].erase(no)
	update_hand(peer_id,O_id,card_button)
	card_button = get_node("/root/main/scene_holder/game/cards/"+str(peer_id)+"_"+str(no))
	var name = card_button.get_meta("card_name",card_button)
	print("aaaa:",card_button)
	#card_button.mouse_entered.disconnect(_on_player_hover)
	#card_button.mouse_exited.disconnect(_on_player_not_hover)
	#player_discard[peer_id][no] = {
		#"card_name": card_button.get_meta("card_name",card_button),
		#"owner": card_button.get_meta("owner",card_button),
		#"type": card_button.get_meta("type",card_button),
		#"value": card_button.get_meta("value",card_button),
		#"Stage": card_button.get_meta("Stage",card_button),
		#"no": card_button.get_meta("no",card_button)
	#}


func _on_tween_finished(card_button,texture_path):
	var tween = create_tween()
	card_button.texture_normal = load(texture_path)
	tween.tween_property(card_button, "scale", Vector2(1,1), 0.1)


func _on_player_deck_pressed(card_button: TextureButton):
	var moew_c = get_node("/root/main/scene_holder/game/moew_click")
	moew_c.disabled = true
	moew_click_cout = 0
	var card_cen = get_node("/root/main/scene_holder/game/cards/0")
	if card_cen != null:
		var texture_path = card_texture_path + "black_card.png"
		card_cen.texture_normal = load(texture_path)
	var data = {
	"card_name": card_button.get_meta("card_name",card_button),
	"owner": card_button.get_meta("owner",card_button),
	"type_card": card_button.get_meta("type",card_button),
	"room_id": room_id,
	"Stage": card_button.get_meta("Stage",card_button),
	"no_card": card_button.get_meta("no_card",card_button),
	}
	ws_manager.send_message("game_state", data)
	
	
func _on_player_hover(card_button: TextureButton):
	var size
	var log_info_panel = preload(log_info)
	var new_log_info_panel = log_info_panel.instantiate()
	var log = get_node("/root/main/scene_holder/game/log")
	var type = card_button.get_meta("type",card_button)
	var posi = card_button.global_position
	log.add_child(new_log_info_panel)
	log.z_index = 999999
	print("❌❌❌❌❌❌❌❌❌❌hover", card_button.get_meta("card_name",card_button))
	if type == "land":
		var card_name = card_button.get_meta("card_name",card_button)
		var log_name = new_log_info_panel.get_node("VBoxContainer/name")
		var ability_text = new_log_info_panel.get_node("VBoxContainer/ability_text")
		var description_text = new_log_info_panel.get_node("VBoxContainer/description_text")
		var card_name_new = all_in_box.WONDER_INFO[card_name][0]
		var ability = all_in_box.WONDER_INFO[card_name][1]
		var description = all_in_box.WONDER_INFO[card_name][2]
		log_name.text = str(card_name_new)
		ability_text.text = str(ability)
		description_text.text = str(description)
		
		size = card_button.size
		
	elif type == "token":
		var card_name = card_button.get_meta("card_name",card_button)
		var log_name = new_log_info_panel.get_node("VBoxContainer/name")
		var ability_text = new_log_info_panel.get_node("VBoxContainer/ability_text")
		var description_text = new_log_info_panel.get_node("VBoxContainer/description_text")
		var card_name_new = all_in_box.TOKEN_INFO[card_name][0]
		var ability = all_in_box.TOKEN_INFO[card_name][1]
		var description = all_in_box.TOKEN_INFO[card_name][2]
		log_name.text = str(card_name_new)
		ability_text.text = str(ability)
		description_text.text = str(description)
		size = card_button.size
		
	elif type == "leader":
		var card_name = card_button.get_meta("card_name",card_button)
		var log_name = new_log_info_panel.get_node("VBoxContainer/name")
		var ability_text = new_log_info_panel.get_node("VBoxContainer/ability_text")
		var description_text = new_log_info_panel.get_node("VBoxContainer/description_text")
		var card_name_new = all_in_box.LEADER_INFO[card_name][0]
		var ability = all_in_box.LEADER_INFO[card_name][1]
		var description = all_in_box.LEADER_INFO[card_name][2]
		log_name.text = str(card_name_new)
		ability_text.text = str(ability)
		description_text.text = str(description)
		
		size = card_button.size
		
	else:
		var card_name = card_button.get_meta("card_name",card_button)
		var left = card_button.get_meta("left",card_button)
		var value = card_database.CARDS[card_name][0]
		size = card_button.size
		
		var log_name = new_log_info_panel.get_node("VBoxContainer/name")
		var ability_text = new_log_info_panel.get_node("VBoxContainer/ability_text")
		var description_text = new_log_info_panel.get_node("VBoxContainer/description_text")
		var card_name_new = all_in_box.CARDS_INFO[card_name][0]
		var ability = all_in_box.CARDS_INFO[card_name][1]
		var description = all_in_box.CARDS_INFO[card_name][2]
		log_name.text = str(card_name_new)
		if (card_name == "asset_3" || card_name == "science_3"):
			ability_text.text = str(ability) + "(ใช้ได้อีก "+str(left)+"+)"
		else:
			ability_text.text = str(ability)
		description_text.text = str(description)

		
		
	posi += Vector2(size.x,0)
	new_log_info_panel.position = posi


func _on_player_not_hover(card_button: TextureButton):
	
	var my_log_panel = get_node("/root/main/scene_holder/game/log")
	if my_log_panel != null:
		for child in my_log_panel.get_children():
				child.queue_free()
	
func _on_player_moew_pressed():
	var texture_path
	var card_button = get_node("/root/main/scene_holder/game/cards/0")
	var card_name = card_button.get_meta("card_name",card_button)
	if moew_click_cout == 0:
		texture_path = card_texture_path + card_name + ".png"
		card_button.texture_normal = load(texture_path)
		moew_click_cout = 1
	else:
		texture_path = card_texture_path + "black_card.png"
		card_button.texture_normal = load(texture_path)
		moew_click_cout = 0
func input():pass

func endturn():pass

func _on_player_pressed_box(toggled_on: bool,player_key) -> void:
	print("❌❌❌_on_player_pressed_box:",player_key)
	if !ignore_toggle:
		return
	var box = get_node("/root/main/scene_holder/game/box")
	if box != null:
			for child in box.get_children():
					child.queue_free()
					
	ignore_toggle = false
	for p in player_orders_new:
		if p != player_key:
			print("❌❌❌p:",p)
			print("❌❌❌player_key:",player_key)
			var button = get_node("/root/main/scene_holder/game/" +str(p)+"/HBoxContainer2/Panel5/box")
			
			button.button_pressed = false
			
			
	
	if toggled_on:
		var box_s = preload(box_scenes)
		var new_box_s = box_s.instantiate()
		box.add_child(new_box_s)
		var count = 0
		var vbox = new_box_s.get_node("VBoxContainer")
		var h_con = vbox.get_node("row1")
		if player_token.has(player_key):
			for token in player_token[player_key]:
				if count == 4:
					h_con = HBoxContainer.new()
					vbox.add_child(h_con)
				var token_button = token.duplicate()
				token_button.visible = true
				h_con.add_child(token_button)
				count = (count + 1)%5
		var score = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score")
		var score_war = score.duplicate()
		if count == 4:
			h_con = HBoxContainer.new()
			vbox.add_child(h_con)
		h_con.add_child(score_war)
		score_war.visible = true
		count = (count + 1)%5
		ignore_toggle = true
	else:
		print("❌❌❌❌❌❌❌❌_on_player_notpressed_box:")
		if box != null:
			for child in box.get_children():
					child.queue_free()
	
	
	
			
func _on_endturn_pressed():
	var id_room = $"../lobby".my_room
	rpc_id(1,"endturn",id_room)


func press_endturn():
	time_count = -100

func _on_timer_timeout() -> void:
	var tbg_path = get_node("/root/main/scene_holder/game/leader_info/" +str(current_turn)+"/tbg")
	var timer = get_node("/root/main/scene_holder/game/leader_info/" +str(current_turn)+"/tbg/timer")
	tbg_path.visible = true
	timer.text = str(time_count)
	if time_count > 0:
		time_count -= 1
	else:
		tbg_path.visible = false
		$Timer.stop()


func _on_leave_pressed() -> void:
	var data = {
	
	"room_id": room_id
	
	}
	ws_manager.send_message("leave_room", data)
	main_node._load_scene("lobby")
