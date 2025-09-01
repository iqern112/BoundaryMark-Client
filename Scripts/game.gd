extends Node2D
#game in client

const player_panel_path = "res://Scenes/game_panel.tscn"
const player_land_panel_path = "res://Scenes/land.tscn"
const player_gold_panel_path = "res://Scenes/golden.tscn"

var notdraw = 0
var no_finit = 0
var time_count
var time = 30
var player_turn_num = 0
var player_turn_num_max = 1
var player_turn = 0
#var land_mark = ["The Great wall","The Great wall","The Great wall"]
var golden_time = ["asset_1","asset_2","asset_3"]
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
var ws_manager

@export var card_texture_path = "res://asset/"  # ตำแหน่งไฟล์รูปการ์ด
@onready var card_database = preload("res://data/card_data.gd")

func _ready():
	ws_manager = get_node("/root/main/ws_manager")
	var main = get_node("/root/main")
	my_player_id = main.player_uid
	ws_manager.ws_message_received.connect(_on_ws_message_received)
	room_id = get_meta("params").room_id if has_meta("params") else ""

func _on_ws_message_received(data: Dictionary):
	print("📥 Received message: %s" % data)
	match data.type:
		"set_time":
			all_info_p_card = data.send_card_data
			print("time: ",all_info_p_card)
			start_turn()
		"error":
			print("❌ Error: %s" % data.error)
		"game-state":
			setup_first(data)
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
			print("❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌")
			update(0)
		"chose_token":
			all_info_p_card = data.send_card_data
			token()
		"update_token":
			all_info_p_card = data.send_card_data
			update_token(0)
			update(0)
		"token_status":
			all_info_p_card = data.send_card_data
			token_status()
		"war_time":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			update(2)
			update_score_war()
			
				

#@rpc("authority")
func setup_first(data):
	print("sadasad")
	all_info_p_card = data.send_card_data
	
	 # กำหนด ID ของผู้เล่นปัจจุบัน
	num_p = all_info_p_card.players.size()
	for player_key in all_info_p_card.players:
		player_orders.append(player_key)
	if num_p == 2:
		player_deck_position = [Vector2(505, 460), Vector2(1315, 460)]
		player_penal_position = [Vector2(660,670),Vector2(660,10)]
		penal_rotation = [0,180]
		for i in range(num_p):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
		for i in range(3):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+3))
			token_status.visible = false
	elif num_p == 3:
		player_deck_position = [Vector2(505, 870), Vector2(1315, 870), Vector2(875, 50)]
		player_penal_position = [Vector2(660,670),Vector2(1340,340),Vector2(5,340)]
		penal_rotation = [0,270,90]
		for i in range(num_p):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
		for i in range(2):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+4))
			token_status.visible = false
	elif num_p == 4:
		player_deck_position = [Vector2(505, 870), Vector2(1315, 870), Vector2(1330, 65), Vector2(505, 65)]
		player_penal_position = [Vector2(660,670),Vector2(1340,340),Vector2(660,10),Vector2(5,340)]
		penal_rotation = [0,270,180,90]
		for i in range(num_p):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
		for i in range(1):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+4))
			token_status.visible = false
	setup_decks()

func setup_decks():
	center_token["central_token"] = {
			
			}
	create_card_buttons(str(0), central_deck_position,0,0)
	for i in range(4):
		create_token_buttons(i+1,0)
	# หา index ของตัวเองใน player_orders
	var my_index = player_orders.find(my_player_id)


	# ตรวจสอบว่าเจอไอดีตัวเองหรือไม่
	if my_index == -1:
		print("Error: My player ID not found in player_orders!")
		return  # หยุดทำงานหากไม่พบ ID ตัวเอง

	# วนลูปสร้างการ์ดของผู้เล่นที่เหลือ
	for i in range(num_p):  
		var next_index = (my_index + i) % num_p  # หา index ของผู้เล่นถัดไป
		var next_player_id = player_orders[next_index]  # ดึง player_id ของผู้เล่นถัดไป
		player_hand[next_player_id] = {
			"asset": {},
			"science": {},
			"militaly": {},
			"score": {}
			}
		player_discard[next_player_id] = {
			
			}
		player_land[next_player_id] = {
			
			}
		player_token[next_player_id] = [
			
			]
		player_warScore[next_player_id] = 0
			
			
		no_curet[next_player_id] = 1
		player_orders_new.append(next_player_id)
		create_card_buttons(next_player_id, player_deck_position[i],0,0) # สร้างการ์ดในตำแหน่งที่เหมาะสม
		create_p_panel(next_player_id,player_penal_position[i],penal_rotation[i])
		var endturn = get_node("/root/main/scene_holder/game/"+str(my_player_id)+"/HBoxContainer/Panel5/endturn/endturn")
		endturn.pressed.connect(func(): _on_endturn_pressed())
		#start_turn()


func start_turn():
	var p_turn = all_info_p_card["current_turn"]
	print("heyeyeye: ",p_turn)
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = true
	var parent = black_gold.get_parent()
	parent.move_child(black_gold, parent.get_child_count() - 1)
	
	if p_turn == my_player_id:
		black_gold.visible = false
	time_count = all_info_p_card["time_set"]
	$Timer.start()

func create_token_buttons(i,staus):
	var peer_id
	var texture_path
	var texture_path1
	var O_index
	var token_name
	var position_token
	var token_button = TextureButton.new()
	
	
	position_token = get_node("/root/main/scene_holder/game/token_location").global_position
	if staus == 0:
		token_name = all_info_p_card["show_central_token"][i-1]
	elif staus == 1:
		if all_info_p_card["show_central_token"].size() != 4:
			center_token["central_token"].erase(4)
			return
		token_name = all_info_p_card["show_central_token"][i-1]
		
	texture_path = card_texture_path + "Token_back.png"
	texture_path1 = card_texture_path + token_name + ".png"
	
	print("ada:",token_name)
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
		var tween = create_tween()
		tween.tween_property(token_button, "global_position", new_position_token, 0.5)
		var tween2 = create_tween()
		tween2.tween_property(token_button, "scale", Vector2(0,1), 0.2)
		tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path1))
	
	
	

	

func create_card_buttons_land_mark(p_id,card_name,position_card,rotation_i,i):
	var texture_path
	var O_index
	var wird = 100
	var position_card_own
	var card_button = TextureButton.new()
	index = index + 1
	
	texture_path = card_texture_path + card_name + ".png"
	
	#if count_glod == 3:
		#count_glod = 0
		#hight_gold_count = hight_gold_count + 1
	#position_card.y -= 200*hight_gold_count
	if p_id == my_player_id:
		position_card_own = get_node("/root/main/scene_holder/game/" +str(p_id)+"/land/ScrollContainer/HBoxContainer/VBoxContainer"+str(count_glod))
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
	card_button.set_meta("Stage",i + 1)
	
	card_button.name = str(str(p_id)+"_land_"+str(i + 1))
	
	
	

	#card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
	#card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
	#card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
	card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	
	card_button.rotation_degrees = rotation_i
	card_button.z_index = index
	
	
	

	
	card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))


func create_card_buttons_gold(p_id,O_id,card_name, node_gold,rotation_i,i):
	var texture_path
	var O_index
	var wird = 100
	var card_button = TextureButton.new()
	index = index + 1
	
	texture_path = card_texture_path + card_name + ".png"
	
	#if count_glod == 3:
		#count_glod = 0
		#hight_gold_count = hight_gold_count + 1
	#position_card.y -= 200*hight_gold_count
	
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
	var card_button = TextureButton.new()
	
	if status == 2:
		if int(p_id) == 0:
			card_name = all_info_p_card["old_central_deck"]
			texture_path = card_texture_path + "disable_1.png"
			#texture_path = card_texture_path + card_name + ".png"
			
			
		else:
			card_name = all_info_p_card["players"][p_id]["old_deck"]
			texture_path = card_texture_path + card_name + ".png"
			O_index = player_orders_new.find(p_id)
	else:
		if int(p_id) == 0:
			card_name = all_info_p_card["show_central_deck"]
			texture_path = card_texture_path + "disable_1.png"
			#texture_path = card_texture_path + card_name + ".png"
			
			
		else:
			card_name = all_info_p_card["players"][p_id]["deck"]
			texture_path = card_texture_path + card_name + ".png"
			O_index = player_orders_new.find(p_id)
		
	card_button.texture_normal = load(texture_path)
	var type = card_database.CARDS[card_name][1]
	print("name:",card_name)
	card_button.set_meta("card_name",card_name)
	card_button.set_meta("owner",p_id)
	card_button.set_meta("type",type)
	
	card_button.name = str(p_id)
	
	#print(num_p)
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
	
	
	

	$cards.add_child(card_button)


func create_p_panel(next_player_id,penal_position,rotation_i):
	var panel = preload(player_panel_path)
	var new_panel = panel.instantiate()
	new_panel.position = penal_position
	new_panel.rotation_degrees = rotation_i
	new_panel.set_meta("owner",next_player_id)
	new_panel.name = str(next_player_id)
	add_child(new_panel)

@rpc("authority")
func chard_gold(peer_id,O_id):
	pass

@rpc("authority")
func update_plus():
	var player_key = str(all_info_p_card["players"])
	var land_mark = all_info_p_card["show_central_lands"]
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = true
	var parent = black_gold.get_parent()
	parent.move_child(black_gold, parent.get_child_count() - 1)
	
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
		for i in range(land_mark.size()):
			var card_name = land_mark[i]
			create_card_buttons_land_mark(player_key,card_name,posi_land_new,0,i)
		no_finit = 5
		notdraw = 0
		card_button.queue_free()

@rpc("authority")
func update_land():
	var player_key = all_info_p_card["players"].keys()[0]
	var Stage = all_info_p_card["players"][player_key]["land"].keys()[0]
	var card_name = all_info_p_card["players"][player_key]["land"][Stage]
	var new_stage = int(Stage)
	new_stage = (new_stage % 4) - 1
	if(new_stage == -1):
		new_stage = 0
	
	var card_button
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	if player_key == my_player_id:
		card_button = get_node("/root/main/scene_holder/game/" +str(player_key)+"/land/ScrollContainer/HBoxContainer/VBoxContainer"+str(new_stage)+"/"+str(player_key)+"_land_"+str(Stage))
		card_button.get_parent().remove_child(card_button)
		$cards.add_child(card_button)
		var cname = card_button.get_meta("card_name",card_button)
		var land_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/land")
		
		print("jjjjjj:",card_button)
		print("nnnnnn:",cname)
		#print(O_id)
		
		
		
		
		
		player_land[player_key][player_land[player_key].size() + 1] = card_button
		
		print("dada:",player_land)
			
		var w_index = player_orders_new.find(player_key)
		var deck_posi
		
		var O_index = player_orders_new.find(player_key)
		deck_posi = player_deck_position[O_index]
			
		var tween = create_tween()
		tween.tween_property(card_button, "global_position", posi, 0.5)
		
		land_new.queue_free()
		#for num_land in range(land_mark.size()):
			#var card_button_land = get_node("/root/Main/game/cards/"+str(peer_id)+"_land_"+str(num_land + 1))
			#print("what:",card_button_land)
			#if card_button == card_button_land:
				#pass
			#elif card_button_land == null:
				#pass
			#else:
				#card_button_land.queue_free()
		
		card_button.name = str(str(player_key)+"_land_mark_"+str(player_land[player_key].size()))
		card_button.disabled = true
		card_button.set_meta("Stage",player_land[player_key].size() + 1)
		card_button.z_index = index
		#print(player_hand[peer_id])
		#print(card_button.z_index)
		var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
		black_gold.visible = false
		land_new.visible = false
		player_turn_num += 1
		no_finit = 1
	else:
		var w_index = player_orders_new.find(player_key)
		count_glod = 0
		hight_gold_count = 0
		create_card_buttons_land_mark(player_key,card_name,posi,penal_rotation[w_index],player_land[player_key].size())
		card_button = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+"_land_"+str(player_land[player_key].size() + 1))
		card_button.disabled = true
		player_land[player_key][player_land[player_key].size() + 1] = card_button
		card_button.name = str(str(player_key)+"_land_mark_"+str(player_land[player_key].size()))
		
		var tween = create_tween()
		tween.tween_property(card_button, "global_position", posi, 0.5)
		
		var cname = card_button.get_meta("card_name",card_button)
		
		
		var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
		black_gold.visible = false
		player_turn_num += 1
		no_finit = 1
	update(0)



@rpc("authority")
func update_gold():
	var card_button
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = true
	var parent = black_gold.get_parent()
	parent.move_child(black_gold, parent.get_child_count() - 1)
	
	for player_key in all_info_p_card.players:
		if all_info_p_card["players"][player_key].has("player_hand"):
			for playerHands_type in all_info_p_card["players"][player_key]["player_hand"]:
				var playerHands_type_key = all_info_p_card["players"][player_key]["player_hand"][playerHands_type] #ใหม่
				var player_hand_key = player_hand[player_key]["%s"%playerHands_type] #เก่า
				#print("❌❌❌❌❌", playerHands_type)
				
				#ตรวจใหม่ในเก่า
				for card_in_hand_no in playerHands_type_key:
					#var numcard = playerHands_type_key[card_in_hand_no]
					var card_in_hand = playerHands_type_key[card_in_hand_no].keys()
					var form = playerHands_type_key[card_in_hand_no][card_in_hand[0]]
					
					if card_in_hand_no not in player_hand_key.keys():
						var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel3").global_position
						var posi_gold_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold").global_position
						var gold_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold")
						card_button = get_node("/root/main/scene_holder/game/cards/"+str(form))
						
						var tween = create_tween()
						tween.tween_property(card_button, "global_position", posi, 0.5)  # 0.5 วินาที
						var gold_panel = get_node("/root/main/scene_holder/game/" +str(player_key))
						var w_index = player_orders_new.find(player_key)
	
		
						var name = card_button.get_meta("card_name",card_button)
						#print(name)
						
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
							#gold_new.visible = true
							#gold_new.z_index = index
							count_glod = 0
							hight_gold_count = 0
							for i in range(golden_time.size()):
								var card_name = golden_time[i]
								create_card_buttons_gold(player_key,form,card_name,gold_panel.get_node("golden/HBoxContainer"),0,i)
							#card_button = get_node("/root/Main/game/cards/"+str(form))
							#card_button.queue_free()
							no_finit = 2
							#print("2posi:",posi)
						else:
							
							#card_button.set_meta("owner",peer_id)
							
							card_button.disabled = true
							#print("ssaa")
						
						
						#card_button.name = str(str(peer_id)+"_"+str(no_curet[peer_id]))
						card_button.rotation_degrees = penal_rotation[w_index]
						card_button.z_index = index
	
	
	
	

@rpc("authority")
func update(Stage):
	#ตรวจสอบdeck ก่อน
	var O_index
	var deck_posi
	var card_button
	#card_button = get_node("/root/Main/game/cards/"+str(0))
	#if card_button != null:
		#card_button.queue_free()
		#await get_tree().process_frame
		#create_card_buttons(str(0), central_deck_position,2,0)
	#
	#for player_key in all_info_p_card.players:
		#card_button = get_node("/root/Main/game/cards/"+str(player_key))
		#if card_button != null:
			#card_button.queue_free()
			#await get_tree().process_frame
			#O_index = player_orders_new.find(player_key)
			#deck_posi = player_deck_position[O_index]
			#create_card_buttons(player_key, deck_posi,2,0)
	
	for player_key in all_info_p_card.players:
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
							print("❌", no_card)
							out_hand(player_key,player_key,no_card)
			for playerHands_type in all_info_p_card["players"][player_key]["player_hand"]:
				var playerHands_type_key = all_info_p_card["players"][player_key]["player_hand"][playerHands_type] #ใหม่
				var player_hand_key = player_hand[player_key]["%s"%playerHands_type] #เก่า
				#ตรวจใหม่ในเก่า
				for card_in_hand_no in playerHands_type_key:
					#var numcard = playerHands_type_key[card_in_hand_no]
					var card_in_hand = playerHands_type_key[card_in_hand_no].keys()
					var form = playerHands_type_key[card_in_hand_no][card_in_hand[0]]
					
					if card_in_hand_no not in player_hand_key.keys():
						card_button = get_node("/root/main/scene_holder/game/cards/"+str(form))
						player_hand[player_key]["%s"%playerHands_type][card_in_hand_no] = card_button
						card_button.name = str(str(player_key)+"_"+str(card_in_hand_no))
						print("❌❌❌:stage:", Stage)
						if Stage == 1:
							if player_key == my_player_id:
								var gold_node = get_node("/root/main/scene_holder/game/"+str(player_key)+"/golden")
								gold_node.queue_free()
							var tween2 = create_tween()
							var texture_path = card_texture_path + card_in_hand[0] + ".png"
							tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
							tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
							var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
							black_gold.visible = false
						update_hand(player_key,form,card_button)
						O_index = player_orders_new.find(form)
						deck_posi = player_deck_position[O_index]
						if (Stage != 2):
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
							
								
			
		
func token_status():
	var token_status
	var texture_path
	if all_info_p_card["token_status"] != 0: 
		for i in range(all_info_p_card["token_status"]):
			var token_status_num = i + 1
			token_status = get_node("/root/main/scene_holder/game/token_status"+str(token_status_num))
			if token_status.get_meta("status",token_status) == "bird":
				var tween2 = create_tween()
				texture_path = card_texture_path + "token_war" + ".png"
				tween2.tween_property(token_status, "scale", Vector2(0,1), 0.1)
				tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_status,texture_path))
		
				token_status.set_meta("status","war")
				token_num = token_num + 1
	elif all_info_p_card["token_status"] == 0 && token_num != 0:
		for token_no in range(num_p):
			var tween3 = create_tween()
			token_status = get_node("/root/main/scene_holder/game/token_status"+str(token_no + 1))
			texture_path = card_texture_path + "token_brid" + ".png"
			tween3.tween_property(token_status, "scale", Vector2(0,1), 0.1)
			tween3.connect("finished", Callable(self, "_on_tween_finished").bind(token_status,texture_path))
			
			token_status.set_meta("status","bird")
			token_num = 0
				
func update_score_war():
	for player_key in all_info_p_card.players:
		if player_key == my_player_id:
			if all_info_p_card["players"][player_key].has("player_warScore"):
				var score = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score")
				var num = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/num")
				score.visible = true
				num.visible = true
				score = score.get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score/Label")
				num = score.get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/num/Label")
				num.text = str(all_info_p_card["players"][player_key]["player_warScore"])
	
func cal_card(peer_id,typenew):
	var war_score1 = 0
	var war_score2 = 0
	
	var del_discard_no = []
	if typenew == "militaly":
		var card = player_hand[peer_id]["%s"%typenew].keys()
		var token_status
		var card_b = player_hand[peer_id]["%s"%typenew][card[card.size()-1]]
		var value = card_b.get_meta("value",card_b)
		var texture_path
		for i in range(value):
			if token_num <= num_p:
				token_status = get_node("/root/main/scene_holder/game/token_status"+str(token_num))
				var tween2 = create_tween()
				texture_path = card_texture_path + "token_war" + ".png"
				tween2.tween_property(token_status, "scale", Vector2(0,1), 0.1)
				tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_status,texture_path))
				token_num = token_num + 1
				
		
		if token_num > num_p:
			for p in player_orders_new:
				peer_id = p
				card = player_hand[peer_id]["%s"%typenew].keys()
				if card == []:
					pass
				else:
					
					var total_value = 0
					
					for j in range(card.size()):
						var card_no = card[j]
						var card_button  = player_hand[peer_id]["%s"%typenew][card_no]
						
						total_value = total_value + 1
						print("card:%s  value:%f"%[typenew,1])
						print("total:%f"%total_value)
					
					war_score1 = total_value
					
			for p in player_orders_new:
				del_discard_no = []
				peer_id = p
				card = player_hand[peer_id]["%s"%typenew].keys()
				var O_index = player_orders_new.find(peer_id)
				var O_index_next = (O_index + 1)%num_p
				var O_index_back = O_index - 1
				if O_index_back == -1:
					O_index_back = num_p - 1
				var o_id = player_orders_new[O_index_next]
				
				
				card = player_hand[o_id]["%s"%typenew].keys()
				if card == []:
					pass
				else:
					
					var total_value = 0
					
					for j in range(card.size()):
						var card_no = card[j]
						var card_button  = player_hand[o_id]["%s"%typenew][card_no]
						
						total_value = total_value + 1
						print("card:%s  value:%f"%[typenew,1])
						print("total:%f"%total_value)
					
					war_score2 = total_value
					
				var total_value1 = war_score1
				var total_value2 = war_score2
				print("total_value1:%f"%total_value1)
				print("total_value2:%f"%total_value2)
				if total_value1 < total_value2:
					pass
				elif total_value1 > total_value2:
					player_warScore[peer_id] = player_warScore[peer_id] + 1
					if peer_id == my_player_id:
						var score = get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/Panel5/score")
						var num = get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/Panel5/num")
						score.visible = true
						num.visible = true
						score = score.get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/Panel5/score/Label")
						num = score.get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/Panel5/num/Label")
						num.text = str(player_warScore[peer_id])
					
				if num_p == 2:
					pass
				else:
					o_id = player_orders_new[O_index_back]
					
					card = player_hand[o_id]["%s"%typenew].keys()
					if card == []:
						pass
					else:
						
						var total_value = 0
						
						for j in range(card.size()):
							var card_no = card[j]
							var card_button  = player_hand[o_id]["%s"%typenew][card_no]
							
							total_value = total_value + 1
							print("card:%s  value:%f"%[typenew,1])
							print("total:%f"%total_value)
						
						war_score2 = total_value
						
					total_value1 = war_score1
					total_value2 = war_score2
					print("total_value1:%f"%total_value1)
					print("total_value2:%f"%total_value2)
					if total_value1 < total_value2:
						pass
					elif total_value1 > total_value2:
						player_warScore[peer_id] = player_warScore[peer_id] + 1
						if peer_id == my_player_id:
							var score = get_node("/root/main/game/" +str(peer_id)+"/HBoxContainer2/Panel5/score")
							var num = get_node("/root/main/game/" +str(peer_id)+"/HBoxContainer2/Panel5/num")
							score.visible = true
							num.visible = true
							score = score.get_node("/root/main/game/" +str(peer_id)+"/HBoxContainer2/Panel5/score/Label")
							num = score.get_node("/root/main/game/" +str(peer_id)+"/HBoxContainer2/Panel5/num/Label")
							num.text = str(player_warScore[peer_id])
				
				
					
				
				card = player_hand[peer_id]["%s"%typenew].keys()
				if card == []:
						pass
				else:
					for j in range(card.size()):
						var card_no = card[j]
						var card_button  = player_hand[peer_id]["%s"%typenew][card_no]
						var name = card_button.get_meta("card_name",card_button)
						
						if name == "militaly_1":
							pass
						else:
							del_discard_no.append(card_no)
							out_hand(peer_id,peer_id,card_no)
					if del_discard_no == []:
						player_turn_num += 1
						no_finit = 1
						return
					for j in range(del_discard_no.size()-1):
						var del_discard = del_discard_no[j]
						var card_button = get_node("/root/main/game/cards/%d_%d"%[peer_id,del_discard])
						card_button.queue_free()
						print("sssssssssssssssssssssssssssssssssssssssssssssss:",del_discard_no)
					old_discard.append(peer_id)
					old_discard.append(del_discard_no[del_discard_no.size()-1])
				
				
				for token_no in range(token_num):
					var tween3 = create_tween()
					token_status = get_node("/root/Main/game/token_status"+str(token_no + 1))
					texture_path = card_texture_path + "token_brid" + ".png"
					tween3.tween_property(token_status, "scale", Vector2(0,1), 0.1)
					tween3.connect("finished", Callable(self, "_on_tween_finished").bind(token_status,texture_path))
					print("what222")
				
			token_num = 1
			player_turn_num += 1
			no_finit = 1
			return
		player_turn_num += 1
		no_finit = 1
		
		return
	var type = player_hand[peer_id].keys()
	for i in range(type.size()):
		var hand_cout = []
		var total_value = 0
		var type_a = type[i]
		var card = player_hand[peer_id]["%s"%type_a].keys()
		if str(type_a) == "militaly" || str(type_a) == "score":
			pass
		else:
			for j in range(card.size()):
				var card_no = card[j]
				var card_button  = player_hand[peer_id]["%s"%type_a][card_no]
				var value = card_button.get_meta("value",card_button)
				total_value = total_value + value
				print("card:%s  value:%f"%[type_a,value])
				print("total:%f"%total_value)
				hand_cout.append(card_no)
				if total_value >= 1:
					var left = total_value - 1
					for h in hand_cout:
						print("h1sdw:",hand_cout)
						print("h:",h)
						if left == -1:pass
						elif left == 0:
							var card_check  = player_hand[peer_id]["%s"%type_a][h]
							var card_check_value = card_check.get_meta("value",card_check)
							if card_check_value == left:
								hand_cout.erase(h)
								print("card:%s  del:%f"%[h,card_check_value])
						else:
							var card_check  = player_hand[peer_id]["%s"%type_a][h]
							var card_check_value = card_check.get_meta("value",card_check)
							if card_check_value == left:
								hand_cout.erase(h)
								print("card:%s  del:%f"%[h,card_check_value])
								left = -1
								
					if type_a == "science":
						token()
					elif type_a == "asset":
						landmark() #ทำแยกออกมาเพื่อให้ สมประกอบ คิดดีๆนึกให้ออกขี้เกียจเขียนเยอะเข้าใจ?
					for h in hand_cout:
						var card_check  = player_hand[peer_id]["%s"%type_a][h]
						var card_check_value = card_check.get_meta("value",card_check)
						if card_check_value == 1.0/8.0:
							print("found 1/8")
						else:
							del_discard_no.append(h)
							out_hand(peer_id,peer_id,h)
						
	if del_discard_no == []:
		player_turn_num += 1
		no_finit = 1
		return
	if old_discard != []:
		var dis_old = get_node("/root/main/game/cards/%d_%d"%[old_discard[0],old_discard[1]])
		dis_old.queue_free()
		old_discard = []
	for j in range(del_discard_no.size()-1):
		var del_discard = del_discard_no[j]
		var card_button = get_node("/root/main/game/cards/%d_%d"%[peer_id,del_discard])
		card_button.queue_free()
		print("sssssssssssssssssssssssssssssssssssssssssssssss:",del_discard_no)
	old_discard.append(peer_id)
	old_discard.append(del_discard_no[del_discard_no.size()-1])
	



func token():
	var player_key = all_info_p_card.players
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = true
	var parent = black_gold.get_parent()
	parent.move_child(black_gold, parent.get_child_count() - 1)
	if player_key == my_player_id:
		for i in center_token["central_token"]:
			var token_button = get_node("/root/main/scene_holder/game/cards/"+str(i))
			var parent2 = token_button.get_parent()
			parent2.move_child(token_button, parent2.get_child_count() - 1)
			token_button.disabled = false
		no_finit = 3
	
func landmark():
	var player_key = all_info_p_card.players
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = true
	var parent = black_gold.get_parent()
	parent.move_child(black_gold, parent.get_child_count() - 1)
	var texture_path
	var wird = 100
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	
	
	
	
	if player_key == my_player_id:
		var card_button = TextureButton.new()
		$cards.add_child(card_button)
		card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
		index = index + 1
		texture_path = card_texture_path + "plus" + ".png"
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
	print("update_hand: ",peer_id)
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
		player_hand[peer_id]["%s"%type][j].rotation_degrees = penal_rotation[w_index]
		tween.tween_property(player_hand[peer_id]["%s"%type][j], "global_position", posi_O, 0.5)  # 0.5 วินาที
		index = index+1
	
	if O_id == str(0):
		var tween2 = create_tween()
		var texture_path = card_texture_path + name + ".png"
		tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
		tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))

@rpc("authority")
func update_token(state):
	var token_button
	var player_key = all_info_p_card["players"].keys()[1]
	var no = int(all_info_p_card["players"][player_key]["token"])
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
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5").global_position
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
			var tween2 = create_tween()
			var texture_path = card_texture_path + token_name + ".png"
			tween2.tween_property(token_button, "scale", Vector2(0,1), 0.1)
			tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path))
		index = index+1
	token_button.disabled = true
	if state == 1:
		for token_no in center_token["central_token"]:
			token_button = center_token["central_token"][token_no]
			token_button.disabled = true
	else:
		var position_token = get_node("/root/main/scene_holder/game/token_location").global_position
		if center_token["central_token"].has(4):
			token_button = center_token["central_token"][4]
			token_name = token_button.get_meta("card_name",token_button)
			center_token["central_token"][no] = token_button
			token_button.name = str(no)
			token_button.set_meta("Stage",no)
			
			var tween2 = create_tween()
			var texture_path = card_texture_path + token_name + ".png"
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
		
	player_turn_num += 1
	no_finit = 1
	#if O_id == 0:
		#var tween2 = create_tween()
		#var texture_path = card_texture_path + name + ".png"
		#tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
		#tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
	var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	black_gold.visible = false
		
#@rpc("authority")
func out_hand(peer_id,O_id,no):
	#print("sssssss:",player_hand)
	
	var discard_slot
	var card_button
	card_button = get_node("/root/main/scene_holder/game/cards/"+str(peer_id)+"_"+str(no))
	
	var type = card_button.get_meta("type")
	var posi = get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/"+str(type)).global_position
	discard_slot = get_node("/root/main/scene_holder/game/discard_slot").global_position
	
	var tween = create_tween()
	card_button.rotation_degrees = 0
	tween.tween_property(card_button, "global_position", discard_slot, 0.5)  # 0.5 วินาที
	
	print("aaaa:",card_button.rotation)
	card_button.z_index = index
	player_hand[peer_id]["%s"%type].erase(no)
	update_hand(peer_id,O_id,card_button)
	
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
	#print("aaa:",card_button)
	var data = {
	"card_name": card_button.get_meta("card_name",card_button),
	"owner": card_button.get_meta("owner",card_button),
	"type_card": card_button.get_meta("type",card_button),
	"room_id": room_id,
	"Stage": card_button.get_meta("Stage",card_button),
	}
	#print("sta:",no)
	print("sta1:",data)
	ws_manager.send_message("game_state", data)

@rpc("any_peer")
func input():pass

@rpc("any_peer")
func endturn():pass

func _on_central_deck_pressed(card_button: TextureButton):pass

func _on_endturn_pressed():
	var id_room = $"../lobby".my_room
	rpc_id(1,"endturn",id_room)

@rpc("authority")
func press_endturn():
	time_count = -100

func _on_timer_timeout() -> void:
	#var id = all_info_p_card["current_turn"]
	var endturn = get_node("/root/main/scene_holder/game/"+str(my_player_id)+"/HBoxContainer/Panel5/endturn")
	var endturnb = get_node("/root/main/scene_holder/game/"+str(my_player_id)+"/HBoxContainer/Panel5/endturn/endturn")
	
	endturn.visible = true
	
		
	var endturnl = endturn.get_node("Label")
	endturnl.text = str(time_count)+"s"
	
		
	if time_count > 0:
		time_count -= 1
	else:
		endturn.visible = false
		endturnb.visible = false
		$Timer.stop()
			
		
		
