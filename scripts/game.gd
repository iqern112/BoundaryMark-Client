extends Control
#game in client
@onready var main_node = get_node("/root/main")
const player_panel_path = "res://scenes/game_panel.tscn"
const player_land_panel_path = "res://scenes/land.tscn"
const player_gold_panel_path = "res://scenes/golden.tscn"
const leader_template = "res://scenes/leader_template.tscn"
const log_info = "res://scenes/log_info.tscn"
#const count_deck = "res://scenes/count_deck.tscn"
const moew_click = "res://scenes/moew_click.tscn"
const end_game = "res://scenes/end_game.tscn"
const player_board = "res://scenes/player_score.tscn"
const card_scenes = "res://scenes/card.tscn"
const card_land = "res://scenes/card_land.tscn"
const card_token = "res://scenes/card_token.tscn"
const box_scenes = "res://scenes/box.tscn"
const ingot = "res://scenes/ingot.tscn"
const leave = "res://scenes/leave_sure.tscn"
const hummer = "res://scenes/hummer.tscn"
const divi = "res://scenes/divi.tscn"


var land_s = false
var c_ppp
var focus = false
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
#@onready var land_database = preload("res://data/land_data.gd")
#@onready var leader_database = preload("res://data/leader_data.gd")
#@onready var token_database = preload("res://data/token_data.gd")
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
		"lobby-joined":
			print("🚪 [DEBUG] Received lobby-joined:", data)
			
			# เคลียร์ค่า room_id, is_ready และ UI
			if data.send_card_data == my_player_id:
				get_node("/root/main")._load_scene("lobby")
		"set_time":
			var lo = get_node("/root/main/superloading/loading")
			var s_lo = get_node("/root/main/superloading")
			if s_lo.visible:
				lo.stop()
			
			var time_load = get_node("/root/main/scene_holder/game/time_set")
			var old_le_player
			all_info_p_card = data.send_card_data
			var current_turn_old = current_turn
			if current_turn == null:
				pass
			elif current_turn != all_info_p_card["current_turn"]:
				var le_player = get_node("/root/main/scene_holder/game/leader_info/" +str(current_turn))
				old_le_player = time_load.get_node(str(current_turn)+"/AnimationPlayer")
				
				le_player.get_node("hi_like").play("RESET")
				old_le_player.play("fade_out")
				$Timer.stop()
			current_turn = all_info_p_card["current_turn"]
			if current_turn_old != current_turn:
				if current_turn == my_player_id:
					$nofy/Label.text = "เทิร์นของคุณ"
					$nofy.visible = true
					await get_tree().create_timer(2).timeout
					$nofy.visible = false
				else :
					if current_turn_old != null:
						$nofy/Label.text = "จบเทิร์น"
						$nofy.visible = true
						await get_tree().create_timer(2).timeout
						$nofy.visible = false
				var player_c = time_load.get_node(str(current_turn))
				var le_player = get_node("/root/main/scene_holder/game/leader_info/" +str(current_turn))
				if player_c == null:
					
					player_c = le_player.duplicate()
					player_c.visible = false
					time_load.add_child(player_c)
					print("adwadasdwadasdwadasdawdsadwad")
				le_player.get_node("hi_like").play("hi")
				player_c.get_node("AnimationPlayer").play("fade_come")
				
			await start_turn()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"error":
			print("❌ Error: %s" % data.error)
		"stay":
			var new_data = {"room_id": room_id}
			ws_manager.send_message("here", new_data)
		"skip":
			var p = data.send_card_data
			if p == my_player_id:
				var skip = get_node("/root/main/scene_holder/game/" +str(p)+"/skip")
				skip.visible = true
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"game-state":
			var lo = get_node("/root/main/superloading/loading")
			lo.stat()
			await setup_first(data)
			
			await get_tree().create_timer(10).timeout
			
			var new_data = {"room_id": room_id}
			ws_manager.send_message("finish", new_data)
		"update_game":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			#tick("test")
			await update(0)
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_gold_fix_science":
			all_info_p_card = data.send_card_data
			var p = all_info_p_card["players"].keys()
			if p[0] == my_player_id:
				await update_gold_fix("science")
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"chose_gold_fix_asset":
			all_info_p_card = data.send_card_data
			var p = all_info_p_card["players"].keys()
			if p[0] == my_player_id:
				await update_gold_fix("asset")
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_gold":
			all_info_p_card = data.send_card_data
			await update_gold()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_game_gold":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			await update(1)
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"chose_plus":
			all_info_p_card = data.send_card_data
			landmark("can")
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_plus":
			
			all_info_p_card = data.send_card_data
			
			update_plus("can")
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_plus_pro":
			
			all_info_p_card = data.send_card_data
			if str(all_info_p_card["players"]) == my_player_id:
				landmark("not")
				await update_plus("not")
				var land_new = get_node("/root/main/scene_holder/game/land")
				land_new.visible = false
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_land":
			all_info_p_card = data.send_card_data
			await update_land()
			await update(2)
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"chose_token":
			all_info_p_card = data.send_card_data
			token()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_token":
			all_info_p_card = data.send_card_data
			await update_token(0)
			await update(2)
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"token_status":
			all_info_p_card = data.send_card_data
			await token_status()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"war_time":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			await update(2)
			
			await update_score_war()
			
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"chose_discard":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			chose_discard()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"draw_left_right":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			draw_left_right()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"end_game":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			#end_game_show()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"result_end_game":
			$nofy/Label.text = "จบเกม"
			var fly = preload("res://asset/game_page/fly.png")
			$nofy/Panel.set_texture(fly)
			$nofy/Panel.visible = true
			$nofy.visible = true
			Sfx.play("tada", -10.0)
			await get_tree().create_timer(2).timeout
			$nofy.visible = false
			$nofy/Panel.visible = false
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			await end_game_show()
			result_end_game()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"open_deck":
			
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			open_deck()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_token_can":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			update_token_can()
			tick("token")
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_leader_use":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			await update_leader_use()
			
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"update_land_use":
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			await update_land_use()
			
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"open_cen_deck":
			
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			open_cen_deck()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)
		"re_connext":
			
			all_info_p_card = data.send_card_data
			print("what: ",all_info_p_card)
			if all_info_p_card["who"] == my_player_id:
				var lo = get_node("/root/main/superloading/loading")
				lo.stat()
				await setup_first(data)
				await re_evertihng()
				await token_status()
				#await get_tree().create_timer(30).timeout
				lo.stop()
			var new_data = {"room_id": room_id}
			ws_manager.send_message("ready_con", new_data)

func re_evertihng():
	for player_key in all_info_p_card["players"]:
		if all_info_p_card["players"][player_key].has("player_hand"): #hand part
			for type in all_info_p_card["players"][player_key]["player_hand"]:
				var card_control
				var card_button
				for no_card in all_info_p_card["players"][player_key]["player_hand"][type]:
					var card_name_key = all_info_p_card["players"][player_key]["player_hand"][type][no_card].keys()
					var card_name = card_name_key[0]
					var form = all_info_p_card["players"][player_key]["player_hand"][type][no_card][card_name][0]
					var left = all_info_p_card["players"][player_key]["player_hand"][type][no_card][card_name][1]
					var card = preload(card_scenes)
					card_control = card.instantiate()
					card_button = card_control.get_node("card")
					card_button.get_node("AnimationPlayer").play("RESET")
					
					card_control.name = str(str(player_key)+"_"+str(no_card))
					var texture_path = card_texture_path + card_name + ".png"
					card_button.texture_normal = load(texture_path)
					card_button.set_meta("card_name",card_name)
					card_button.set_meta("owner",form)
					card_button.set_meta("type",type)
					card_button.set_meta("left",left)
					
					card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
					player_hand[player_key]["%s"%type][no_card] = card_control
					var min = card_button.size / 2 
					card_button.pivot_offset = min
					$cards.add_child(card_control)
					#await card_control.tree_entered
				var w_index = player_orders_new.find(player_key)
				var key = player_hand[player_key]["%s"%type].keys()
				var high_max = 100
				var max = 50
				var hight = 50
				if key.size() * max > high_max:
					hight = min(max, high_max / (key.size() - 1))
				var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/"+str(type)).global_position
	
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
						
					
					
					#index = index+1
					player_hand[player_key]["%s"%type][j].get_node("card").z_index = i + 2
					player_hand[player_key]["%s"%type][j].rotation_degrees = penal_rotation[w_index]
					card_control = player_hand[player_key]["%s"%type][j]
					card_button = card_control.get_node("card")
					var parent = card_control.get_parent()
					parent.move_child(card_control, parent.get_child_count() - 1)
					card_control.position = posi_O
					card_button.gui_input.connect(_on_gui_input.bind(card_button))
					card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
					card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
					card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
					card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
					card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
					card_button.disabled = false
					
					
		if all_info_p_card["players"][player_key].has("token"): #tokenpart
			for no_token in all_info_p_card["players"][player_key]["token"]:
				var token_name = all_info_p_card["players"][player_key]["token"][no_token]
				var token = preload(card_token)
				var token_button = token.instantiate()
				player_token[player_key].append(token_button)
				token_button.name = str(player_key)+"_token_"+str(player_token[player_key].size())
				
				var texture_path = card_texture_path + "token/" + token_name + ".png"
				token_button.texture_normal = load(texture_path)
				#var type = card_database.CARDS[card_name][1]
				#var value = card_database.CARDS[card_name][0]
				token_button.mouse_entered.connect(_on_player_hover_scale.bind(token_button))
				token_button.mouse_exited.connect(_on_player_hover_not_scale.bind(token_button))
				token_button.set_meta("card_name",token_name)
				token_button.set_meta("owner",0)
				token_button.set_meta("type","token")
				token_button.set_meta("Stage",player_token[player_key].size())
				token_button.visible = false
				var min = token_button.size / 2 
				token_button.pivot_offset = min
				$cards.add_child(token_button)
				for token_c in player_token[player_key]:
					var t_name = token.get_meta("card_name",token)
					var high = token.get_node("highlight/highlight")
					var hi = token.get_node("highlight")
					
					var stylebox = StyleBoxFlat.new()
					stylebox.bg_color = Color.hex(51525957)
					stylebox.corner_radius_top_left = 40
					stylebox.corner_radius_top_right = 40
					stylebox.corner_radius_bottom_left = 40
					stylebox.corner_radius_bottom_right = 40
					high.add_theme_stylebox_override("panel", stylebox)
					hi.visible = true
					token.y_sort_enabled = false
				
		if all_info_p_card["players"][player_key].has("land"): #landpart
			for foor in all_info_p_card["players"][player_key]["land"]:
				for card_name in all_info_p_card["players"][player_key]["land"][foor]:
					var card_button
					var leader = all_info_p_card["players"][player_key]["leader"]
					var postion_ld_size = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).size
					var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
					var w_index = player_orders_new.find(player_key)
				
					if w_index == 1:
						if num_p == 2:
							posi -= Vector2(0,postion_ld_size.y )
							posi -= Vector2(postion_ld_size.x ,0)
						else:
							posi -= Vector2(0,postion_ld_size.y )
							
					elif w_index == 2:
						if num_p == 3:
							posi -= Vector2(postion_ld_size.x ,0)
							
						elif num_p == 4:
							posi -= Vector2(0,postion_ld_size.y)
							posi -= Vector2(postion_ld_size.x ,0)
					elif w_index == 3:
						posi -= Vector2(postion_ld_size.x ,0)
						
						
					count_glod = 0
					hight_gold_count = 0
					var land = preload(card_land)
					#var card_button = TextureButton.new()
					
					var texture_path = card_texture_path + "landmark/" +leader + "/" +foor + "/" +card_name + ".png"
					card_button = land.instantiate()
					#index = index + 1
					#card_button.get_node("bar").visible = false
					card_button.get_node("hummer").visible = false
					
					
					card_button.disabled = true
					player_land[player_key][player_land[player_key].size() + 1] = card_button
					card_button.position = posi
					card_button.z_index = 1
					
					
					card_button.texture_normal = load(texture_path)
					card_button.set_meta("card_name",card_name)
					card_button.set_meta("owner",player_key)
					card_button.set_meta("type","land")
					card_button.set_meta("value",0)
					card_button.set_meta("Stage",foor)
					card_button.name = str(str(player_key)+"_land_"+str(card_name))
					card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
					$cards.add_child(card_button)
					card_button.gui_input.connect(_on_gui_input.bind(card_button))
					card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
					card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
					card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
					card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
					
					
		if all_info_p_card.has("del_discard_no"): #dis_cardpart
			var no_card = all_info_p_card["del_discard_no"].keys()[0]
			var name_c = all_info_p_card["del_discard_no"][no_card]
			var discard_slot = get_node("/root/main/scene_holder/game/discard_slot").global_position
			var card = preload(card_scenes)
			var card_control = card.instantiate()
			var card_button = card_control.get_node("card")
			card_button.get_node("AnimationPlayer").play("RESET")
			
			card_control.name = str(str(player_key)+"_"+str(no_card))
			var texture_path = card_texture_path + name_c + ".png"
			card_button.texture_normal = load(texture_path)
			card_button.set_meta("card_name",name_c)
			card_button.gui_input.connect(_on_gui_input.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
			card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
			card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
			
			var min = card_button.size / 2 
			card_button.pivot_offset = min
			card_control.position = discard_slot
			card_button.disabled = true
			old_discard.append(card_control)
			$cards.add_child(card_control)
					
					
					
					
		if all_info_p_card["players"][player_key].has("player_warScore"): #war_scorepart
			var score = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score")
			var num = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score/num")
			#score.visible = true
			num.visible = true
			
			num = num.get_node("Label")
			num.text = str(all_info_p_card["players"][player_key]["player_warScore"])
			player_warScore[player_key] = all_info_p_card["players"][player_key]["player_warScore"]
		
		if all_info_p_card.has("moew"):#mewowpart
			var moew = get_node("/root/main/scene_holder/game/"+str(all_info_p_card["moew"])+"/HBoxContainer2/Panel5/cat")
			if moew.visible != true:
				moew.get_node("AnimationPlayer").play("RESET")
				moew.get_node("AnimationPlayer").animation_finished
			var card_cen_control = get_node("/root/main/scene_holder/game/cards/0")
			if card_cen_control != null: 
				if all_info_p_card["moew"] == my_player_id:
					moew_can = "can"
							
							
							
		current_turn = all_info_p_card["current_turn"]						#timepart
		var time_load = get_node("/root/main/scene_holder/game/time_set")
		var player_c = time_load.get_node(str(current_turn))
		if player_c == null:
			var le_player = get_node("/root/main/scene_holder/game/leader_info/" +str(current_turn))
			player_c = le_player.duplicate()
			time_load.add_child(player_c)
		player_c.get_node("AnimationPlayer").play("RESET")
		start_turn()
	
func tick(what):
	if what == "token":
		for player_key in all_info_p_card.players:
			var token_name =  all_info_p_card["players"][player_key]
			var tick = get_node("/root/main/scene_holder/game/"+str(player_key)+"/HBoxContainer2/Panel5/box/tick")
			var control = tick.get_node("Control")
			var anime = tick.get_node("tick")
			var texture_path = card_texture_path + "token/"+str(token_name)+".png"
			
			
			tick.rotation_degrees = 0
			control.texture = load(texture_path)
			tick.visible = true
			anime.play("fade_out")
			
	elif  what == "war_time":
		
		for player_key in all_info_p_card.players:
			if all_info_p_card["players"][player_key].has("player_warScore"):
				if player_warScore[player_key] != all_info_p_card["players"][player_key]["player_warScore"]:
					print("❌❌❌❌❌ tick_war")
					var tick = get_node("/root/main/scene_holder/game/"+str(player_key)+"/HBoxContainer2/Panel5/box/tick")
					var control = tick.get_node("Control")
					var anime = tick.get_node("tick")
					var texture_path = card_texture_path + "token/victory.png"
					var how = all_info_p_card["players"][player_key]["player_warScore"] - player_warScore[player_key]
					var win_count = 0
					var lose_count = 0
					if how > 1:
						
						$nofy/Label2.text = "ได้รับ "+str(int(how)) +" โทเคนคะแนนสงคราม"
						var label = tick.get_node("Label")
						label.text = "x"+str(int(how))
						label.visible = true
					
					if all_info_p_card["players"][player_key].has("win"):
						win_count = all_info_p_card["players"][player_key]["win"].size()
					if all_info_p_card["players"][player_key].has("lose"):
						lose_count = all_info_p_card["players"][player_key]["lose"].size()
					
					if player_key == my_player_id:
						$nofy/Label.text = "ชนะ "+str(win_count)+"    แพ้ "+str(lose_count)
						$nofy/Label2.visible = true
						$nofy.visible = true
						$nofy/drum.play()
						await get_tree().create_timer(4).timeout
						$nofy.visible = false
						$nofy/Label2.visible = false
					tick.rotation_degrees = 0
					control.texture = load(texture_path)
					tick.visible = true
					anime.play("fade_out")
				else:
					if player_key == my_player_id:
						$nofy/Label.text = "แพ้"
					
						$nofy.visible = true
						$nofy/drum.play()
						await get_tree().create_timer(4).timeout
						$nofy.visible = false
			else:
				if player_key == my_player_id:
					$nofy/Label.text = "ไม่ได้อะไร"
					
					$nofy.visible = true
					$nofy/drum.play()
					await get_tree().create_timer(4).timeout
					$nofy.visible = false
				
	elif  what == "test":
		for player_key in all_info_p_card.players:
			
			var tick = get_node("/root/main/scene_holder/game/"+str(player_key)+"/HBoxContainer2/Panel5/box/tick")
			var control = tick.get_node("Control")
			var anime = tick.get_node("tick")
			var texture_path = card_texture_path + "token/victory.png"
			
			
			tick.rotation_degrees = 0
			control.texture = load(texture_path)
			tick.visible = true
			anime.play("fade_out")
	else:
		for player_key in all_info_p_card.players:
			var tick = get_node("/root/main/scene_holder/game/"+str(player_key)+"/HBoxContainer2/Panel5/box/tick")
			var control = tick.get_node("Control")
			var anime = tick.get_node("tick")
			var texture_path = card_texture_path +"for_tick/"+str(what) +".png"
			
			print("lear:",what)
			tick.rotation_degrees = 0
			control.texture = load(texture_path)
			tick.visible = true
			anime.play("fade_out")

func update_token_can():
	for player_key in all_info_p_card.players:
		var token_name =  all_info_p_card["players"][player_key]
		for token in player_token[player_key]:
			var t_name = token.get_meta("card_name",token)
			var high = token.get_node("highlight/highlight")
			var hi = token.get_node("highlight")
			if t_name == token_name:
				var stylebox = StyleBoxFlat.new()
				stylebox.bg_color = Color.hex(51525957)
				stylebox.corner_radius_top_left = 40
				stylebox.corner_radius_top_right = 40
				stylebox.corner_radius_bottom_left = 40
				stylebox.corner_radius_bottom_right = 40
				high.add_theme_stylebox_override("panel", stylebox)
				hi.visible = true
				token.y_sort_enabled = false
				
func update_leader_use():
	for player_key in all_info_p_card.players:
		var leader_name =  all_info_p_card["players"][player_key]
		if leader_name == "Emperor_Caesar":
			await leaderAbility("Caesar_ability",6,3)
		elif leader_name == "King_Ashoka":
			await leaderAbility("Ashoka_ability",6,-10)
		elif leader_name == "King_Ramesses":
			await leaderAbility("Ramesses_ability",5,-10)
		elif leader_name == "Qin_Shi_Huang":
			await leaderAbility("Qin_ability",6,-10)


func leaderAbility(leader:String,time:int,sound:int):
	var im 
	if leader == "Caesar_ability":
		im = preload("res://asset/game_page/Caesar_ability.png")
	elif leader == "Ashoka_ability":
		im = preload("res://asset/game_page/Ashoka_ability.png")
	elif leader == "Ramesses_ability":
		im = preload("res://asset/game_page/Ramesses_ability.png")
	elif leader == "Qin_ability":
		im = preload("res://asset/game_page/Qin_ability.png")
	
	$leaderAb.set_texture(im)
	$leaderAb.visible = true
	Sfx.play(leader)
	await get_tree().create_timer(time).timeout
	$leaderAb.visible = false

func update_land_use():
	for player_key in all_info_p_card.players:
		var land_name =  all_info_p_card["players"][player_key]
		tick(land_name)
		
			
func end_game_show():
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	
	var game = get_node("/root/main/scene_holder/game")
	
	var panel = preload(end_game)
	var new_panel = panel.instantiate()
	#new_panel.z_index = index
	game.add_child(new_panel)
	#new_panel.position = Vector2(250,200)
	var back_button = new_panel.get_node("lobby")
	back_button.pressed.connect(func(): back_room())
	var hide_board = new_panel.get_node("hide_board")
	hide_board.pressed.connect(func(): hide_re())
	$leave.visible = false
	$time_set.visible = false
#gg
func hide_re():
	var end_game = get_node("/root/main/scene_holder/game/end_game")
	end_game.visible = false
	$score_board.visible = true

func _on_score_board_pressed() -> void:
	var end_game = get_node("/root/main/scene_holder/game/end_game")
	end_game.visible = true
	$score_board.visible = false


func result_end_game():
	var end_game_panel = get_node("/root/main/scene_holder/game/end_game/VBoxContainer")
	for order in all_info_p_card["order"]:
		for player_key_no in range(all_info_p_card["order"][order].size()):
			var player_key = all_info_p_card["order"][order][player_key_no]
			
			
			var panel_player_board = preload(player_board)
			var new_panel_player_board = panel_player_board.instantiate()
			#var p_socre = VBoxContainer.new()
			new_panel_player_board.name = player_key
			end_game_panel.add_child(new_panel_player_board)
			var user_name = new_panel_player_board.get_node("HBoxContainer/Panel/UsernameLabel")
			var avatar = new_panel_player_board.get_node("HBoxContainer/Control")
			var color = avatar.get_node("color")
			var frame = avatar.get_node("frame")
			var leader = avatar.get_node("leader")
			var title = new_panel_player_board.get_node("HBoxContainer/Panel/TitleLabel")
			var toltal = new_panel_player_board.get_node("HBoxContainer/Panel/score")
			var order_nation = new_panel_player_board.get_node("HBoxContainer/Panel/ranking")

			if !all_info_p_card["players"][player_key].has("p_socre"):
				all_info_p_card["players"][player_key]["p_socre"] = {"toltal": 0}

			user_name.text = str(player_key).left(4)
			
			title.text = str(all_info_p_card["players"][player_key]["code"])
			toltal.text = "score: "+str(all_info_p_card["players"][player_key]["p_socre"]["toltal"])
			order_nation.text = "ranking: "+str(all_info_p_card["players"][player_key]["score"])
			
			var texture_path = card_texture_path + "room_page/" + str(all_info_p_card["players"][player_key]["leader"])+".png"
			var color_path = card_texture_path + "room_page/" + str(all_info_p_card["players"][player_key]["color"])+ ".png"
			leader.texture = load(texture_path)
			color.texture = load(color_path)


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
		#player_penal_position = [Vector2(660,670), Vector2(660,10)]
		penal_rotation = [0,180]
		for i in range(3):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
			token_status.visible = true
		var token_status4 = get_node("/root/main/scene_holder/game/token_status4")
		token_status4.visible = false
	elif num_p == 3:
		player_deck_position = [Vector2(505, 870), Vector2(1315, 870), Vector2(910, 50)]
		#player_penal_position = [Vector2(660,670), Vector2(1340,340), Vector2(5,340)]
		penal_rotation = [0,270,90]
		for i in range(4):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
			token_status.visible = true
	elif num_p == 4:
		player_deck_position = [Vector2(505, 870), Vector2(1315, 870), Vector2(1315, 45), Vector2(505, 45)]
		#player_penal_position = [Vector2(660,670), Vector2(1340,340), Vector2(660,10), Vector2(5,340)]
		penal_rotation = [0,270,180,90]
		for i in range(4):
			var token_status = get_node("/root/main/scene_holder/game/token_status"+str(i+1))
			token_status.set_meta("status","bird")
			token_status.visible = true
	await get_tree().create_timer(1).timeout
	var lo = get_node("/root/main/superloading/loading")
	lo.finit()
	setup_decks()
	await get_tree().create_timer(1).timeout
	lo.finit()
	await set_leader()
	await get_tree().create_timer(1).timeout
	lo.finit()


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
		var texture_path = card_texture_path +"room_page/" + all_info_p_card["players"][i]["leader"] + ".png"
		new_leader_tem.global_position = postion_ld
		var leader_image = get_node("/root/main/scene_holder/game/leader_info/" +str(i)+"/leader_image")
		leader_image.texture_normal = load(texture_path)
		texture_path = card_texture_path +"room_page/" + all_info_p_card["players"][i]["color"] + ".png"
		var leader_color = get_node("/root/main/scene_holder/game/leader_info/" +str(i)+"/color")
		leader_color.texture = load(texture_path)
		var name_tag = new_leader_tem.get_node("name/Label")
		name_tag.text = str(i).left(4)
		var w_index = player_orders_new.find(i)
		
		
		leader_image.set_meta("card_name",all_info_p_card["players"][i]["leader"])
		leader_image.set_meta("type","leader")
		leader_image.gui_input.connect(_on_gui_input.bind(leader_image))
		leader_image.mouse_entered.connect(_on_player_hover.bind(leader_image))
		leader_image.mouse_exited.connect(_on_player_not_hover.bind(leader_image))
		leader_image.mouse_entered.connect(_on_player_hover_scale.bind(leader_image))
		leader_image.mouse_exited.connect(_on_player_hover_not_scale.bind(leader_image))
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
	
	center_token["central_token"] = {}
	if all_info_p_card.has("show_central_deck"):
		create_card_buttons(str(0), central_deck_position,0,0)
	
	
	
	if all_info_p_card.has("show_central_token"):
		for i in range(all_info_p_card["show_central_token"].size()):
			if all_info_p_card["show_central_token"].size() < 4:
				create_token_buttons(i+1,2)
			else:
				create_token_buttons(i+1,0)
	
	
	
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
		if all_info_p_card["players"][next_player_id].has("deck"):
			create_card_buttons(next_player_id, player_deck_position[i],0,0) # สร้างการ์ดในตำแหน่งที่เหมาะสม
		create_p_panel(next_player_id,penal_rotation[i])
		
		
		
		
		


func start_turn():
	var p_turn = all_info_p_card["current_turn"]
	print("heyeyeye: ",p_turn)
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true#แผ่นใส
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	var moew_c = get_node("/root/main/scene_holder/game/cards/0/card/moew_click")
	
	if p_turn == my_player_id:
		print("moew_can: ",moew_can)
		
		if moew_can == "can":
			if moew_c != null:
				moew_c.visible = true
		else:
			if moew_c != null:
				moew_c.visible = false
		#black_gold.visible = false
	else:
		if moew_c != null:
			moew_c.visible = false
		var plus = get_node("/root/main/scene_holder/game/cards/"+str(my_player_id)+str("_plus"))
		if plus != null:
			var l = get_node("/root/main/scene_holder/game/land")
			var cal = get_node("/root/main/scene_holder/game/cal")
			cal.visible = false
			plus.queue_free()
			l.queue_free()
		var skip = get_node("/root/main/scene_holder/game/" +str(my_player_id)+"/skip")
		if skip.visible == true:
			skip.visible = false
	for player_key in player_orders_new:
		if player_token.has(player_key):
			if turn_old != p_turn:
				for token in player_token[player_key]:
						var t_name = token.get_meta("card_name",token)
						if t_name == "peaceful":
							pass
						elif t_name == "sneak_attack":
							pass
						else:
							var high = token.get_node("hi_like")
							
							high.play("RESET")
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
	if staus == 0 || staus == 2:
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
	token_button.mouse_entered.connect(_on_player_hover_scale.bind(token_button))
	token_button.mouse_exited.connect(_on_player_hover_not_scale.bind(token_button))
	token_button.set_meta("card_name",token_name)
	token_button.set_meta("owner",0)
	token_button.set_meta("type","token")
	token_button.set_meta("Stage",i)
	token_button.name = str(i)
	token_button.pressed.connect(func(): _on_player_deck_pressed(token_button))
	if all_info_p_card.has("count_token"):
		var new_count = token_button.get_node("count_deck")
		var new_count_deck = token_button.get_node("count_deck/count")
		new_count_deck.text = str(int(all_info_p_card["count_token"]))
		new_count.visible = true

	$cards.add_child(token_button)
	token_button.position = position_token
	center_token["central_token"][i] = token_button
	print("adassddd:",center_token["central_token"])
	if staus == 0 || staus == 2:
		token_button.disabled = true
	elif staus == 1:
		for token_no in range(center_token["central_token"].size()):
			token_button = center_token["central_token"][token_no+1]
			token_button.disabled = true
	var min = token_button.size / 2 
	token_button.pivot_offset = min
	if staus == 2:
		for j in range(center_token["central_token"].size()):
			
			var new_position_token = position_token
			new_position_token += Vector2(100+(100*j),0)
			token_button = center_token["central_token"][j+1]
			var new_count1 = token_button.get_node("count_deck")
			new_count1.visible = false
			token_name = token_button.get_meta("card_name",token_button)
			texture_path1 = card_texture_path + "token/" + token_name + ".png"
			var tween = create_tween()
			tween.tween_property(token_button, "global_position", new_position_token, 0.5)
			var tween2 = create_tween()
			tween2.tween_property(token_button, "scale", Vector2(0,1), 0.2)
			tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path1))
			token_button.gui_input.connect(_on_gui_input.bind(token_button))
			token_button.mouse_entered.connect(_on_player_hover.bind(token_button))
			token_button.mouse_exited.connect(_on_player_not_hover.bind(token_button))
			if not token_button.pressed.is_connected(func(): Sfx.play("draw_card")):
				token_button.pressed.connect(func(): Sfx.play("draw_card",-20.0))
	else:
		for j in range(center_token["central_token"].size() - 1):
			
			var new_position_token = position_token
			new_position_token += Vector2(100+(100*j),0)
			token_button = center_token["central_token"][j+1]
			var new_count1 = token_button.get_node("count_deck")
			new_count1.visible = false
			token_name = token_button.get_meta("card_name",token_button)
			texture_path1 = card_texture_path + "token/" + token_name + ".png"
			var tween = create_tween()
			tween.tween_property(token_button, "global_position", new_position_token, 0.5)
			var tween2 = create_tween()
			tween2.tween_property(token_button, "scale", Vector2(0,1), 0.2)
			tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path1))
			token_button.gui_input.connect(_on_gui_input.bind(token_button))
			token_button.mouse_entered.connect(_on_player_hover.bind(token_button))
			token_button.mouse_exited.connect(_on_player_not_hover.bind(token_button))
			if not token_button.pressed.is_connected(func(): Sfx.play("draw_card")):
				token_button.pressed.connect(func(): Sfx.play("draw_card",-20.0))
		


func create_card_buttons_land_mark(p_id,card_name,position_card,rotation_i,foor,status,leader,what):
	var texture_path
	var O_index
	var wird = 100
	var position_card_own
	var land
	var card_button
	var l2 = get_node("/root/main/scene_holder/game/land")
	var l
	if l2 != null:
		l = get_node("/root/main/scene_holder/game/land/land/"+str(card_name))
		if l != null:
			card_button = l.get_node(str(p_id)+"_land_"+str(card_name))
		else:
			land = preload(card_land)
			card_button = land.instantiate()
	else:
		land = preload(card_land)
		card_button = land.instantiate()
	#var card_button = TextureButton.new()
	
	
	
	#index = index + 1
	#card_button.get_node("bar").visible = false
	card_button.get_node("hummer").visible = false
	card_button.self_modulate = Color(1,1,1,1)
	
	
	card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
	if status == "can":
		texture_path = card_texture_path + "landmark/" +leader + "/" +foor + "/" +card_name + ".png"
		#card_button.get_node("bar").visible = true
		card_button.self_modulate = Color(1,1,1,0.5)
		
		if what == "not":
			#card_button.get_node("bar").visible = false
			card_button.disabled = true
		else:
			card_button.gui_input.connect(_on_gui_input.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
			card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
			card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
			card_button.disabled = false
	else:
		texture_path = card_texture_path + "landmark/" +leader + "/" +foor + "/" +card_name + ".png"
		card_button.get_node("bar").visible = false
		card_button.disabled = true
		
	if p_id == my_player_id:
		var land_name
		var V_c
		if l != null:
			V_c = get_node("/root/main/scene_holder/game/land/land/"+str(card_name))
			land_name = V_c.get_node(card_name)
			
		else:
			land_name = Label.new()
			V_c = VBoxContainer.new()
		V_c.name = str(card_name)
		position_card_own = get_node("/root/main/scene_holder/game/land/land/")
		count_glod = (count_glod + 1)%4
		var card_name_new = all_in_box.WONDER_INFO[card_name][0]
		land_name.name = str(card_name)
		land_name.text = str(card_name_new)
		land_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		land_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		land_name.autowrap_mode = TextServer.AUTOWRAP_WORD
		var font: Font = load("res://fonts/eraser/erasdust.ttf")
		land_name.add_theme_font_override("font", font)
		land_name.add_theme_font_size_override("font_size", 20)
		if l == null:
			position_card_own.add_child(V_c)
			V_c.add_child(card_button)
			V_c.add_child(land_name)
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
	#card_button.z_index = index
	#var min = card_button.size / 2 
	#card_button.pivot_offset = min


func create_card_buttons_gold(p_id,O_id,card_name, node_gold,rotation_i,i):
	var texture_path
	var O_index
	var wird = 100
	var card_button = TextureButton.new()
	#index = index + 1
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
	card_button.set_meta("what","gold")
	card_button.set_meta("left",2)
	card_button.name = str(str(p_id)+"_gold_"+str(i+1))
	card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
	card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
	card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
	card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	card_button.rotation_degrees = rotation_i
	#card_button.z_index = index
	node_gold.add_child(card_button)
	card_button.pressed.connect(func(): _on_player_deck_pressed(card_button))
	card_button.gui_input.connect(_on_gui_input.bind(card_button))
	card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
	card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
	card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
	var min = card_button.size / 2 
	card_button.pivot_offset = min

func create_card_buttons(p_id, position_card,status,rotation_i):
	var texture_path
	var O_index
	var card_name

	if status == 1:
		return
	var card = preload(card_scenes)
	#var card_button = TextureButton.new()
	
	
	var card_control = card.instantiate()
	var card_button = card_control.get_node("card")
	card_button.get_node("AnimationPlayer").play("RESET")
	if status == 2:
		if int(p_id) == 0:
			card_name = all_info_p_card["old_central_deck"]
			texture_path = card_texture_path + "black_card.png"
			
			card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
			card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
			if all_info_p_card.has("count_cen"):
				var new_count = card_button.get_node("count_deck")
				var new_count_deck = card_button.get_node("count_deck/count")
				new_count_deck.text = str(int(all_info_p_card["count_cen"]))
				new_count.visible = true
			var new_moew_c = card_button.get_node("moew_click")
			
			new_moew_c.pressed.connect(func(): _on_player_moew_pressed())
			
			
			#texture_path = card_texture_path + card_name + ".png"
		else:
			card_name = all_info_p_card["players"][p_id]["old_deck"]
			texture_path = card_texture_path + card_name + ".png"
			O_index = player_orders_new.find(p_id)
			card_button.gui_input.connect(_on_gui_input.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
			card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
			card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
			if all_info_p_card["players"][p_id].has("count_deck"):
				var new_count = card_button.get_node("count_deck")
				var new_count_deck = card_button.get_node("count_deck/count")
				new_count.text = str(int(all_info_p_card["players"][p_id]["count_deck"]))
				new_count_deck.visible = true
	else:
		if int(p_id) == 0:
			card_name = all_info_p_card["show_central_deck"]
			texture_path = card_texture_path + "black_card.png"
			card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
			card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
			if all_info_p_card.has("count_cen"):
				var new_count = card_button.get_node("count_deck")
				var new_count_deck = card_button.get_node("count_deck/count")
				new_count_deck.text = str(int(all_info_p_card["count_cen"]))
				new_count.visible = true
			var new_moew_c = card_button.get_node("moew_click")
			
			new_moew_c.pressed.connect(func(): _on_player_moew_pressed())
			#texture_path = card_texture_path + card_name + ".png"
		else:
			card_name = all_info_p_card["players"][p_id]["deck"]
			texture_path = card_texture_path + card_name + ".png"
			O_index = player_orders_new.find(p_id)
			card_button.gui_input.connect(_on_gui_input.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
			card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
			card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
			card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
			if all_info_p_card["players"][p_id].has("count_deck"):
				var new_count = card_button.get_node("count_deck")
				var new_count_deck = card_button.get_node("count_deck/count")
				new_count_deck.text = str(int(all_info_p_card["players"][p_id]["count_deck"]))
				new_count.visible = true
	card_button.texture_normal = load(texture_path)
	var type = card_database.CARDS[card_name][1]
	print("name:",card_name)
	card_button.set_meta("card_name",card_name)
	card_button.set_meta("owner",p_id)
	card_button.set_meta("type",type)
	card_button.set_meta("left",1)

	card_control.name = str(p_id)
	card_control.position = position_card
	if num_p == 3:
		if O_index == 2:
			print("not")
		else:
			card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
	elif  num_p == 4:
		if O_index == 2:
			print("not")
		elif O_index == 3:
			print("not")
		else:
			card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
	else:
		card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
	card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
	card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
	card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
	card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if not card_button.is_connected("pressed", Callable(Sfx, "play")):
		card_button.pressed.connect(func(): Sfx.play("draw_card",-20.0))
	card_button.rotation_degrees = rotation_i
	card_button.disabled = true
	var min = card_button.size / 2 
	card_button.pivot_offset = min
	card_control.position = position_card
	
	$cards.add_child(card_control)


func create_p_panel(next_player_id,rotation_i):
	var panel = preload(player_panel_path)
	var new_panel = panel.instantiate()
	var posi = new_panel.global_position
	var panel_size = new_panel.size
	var screen_size = get_viewport().get_visible_rect().size
	new_panel.rotation_degrees = rotation_i
	if rotation_i == 0.0:
		
		posi += Vector2(0,1000)
		posi.x = clamp(posi.x, 0, screen_size.x - panel_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - panel_size.y)
		print("new::",posi)
	elif rotation_i == 90:
		posi -= Vector2(1000,0)
		posi.x = clamp(posi.x, 0, screen_size.x - panel_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - panel_size.y)
	elif rotation_i == 180:
		posi -= Vector2(0,1000)
		posi.x = clamp(posi.x, 0, screen_size.x - panel_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - panel_size.y)
	elif rotation_i == 270:
		posi += Vector2(1000,0)
		posi.x = clamp(posi.x, 0, screen_size.x - panel_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - panel_size.y)
	new_panel.position = posi
	
	new_panel.set_meta("owner",next_player_id)
	new_panel.name = str(next_player_id)
	var box = new_panel.get_node("HBoxContainer2/Panel5/box")
	box.toggled.connect(_on_player_pressed_box.bind(next_player_id))
	var moew = new_panel.get_node("HBoxContainer2/Panel5/cat")
	moew.visible = false
	
	if next_player_id == my_player_id:
		#new_panel.get_node("bar").visible = true
		var skip = new_panel.get_node("skip")
		skip.set_meta("card_name","skip")
		skip.mouse_entered.connect(_on_player_hover_scale.bind(skip))
		skip.mouse_exited.connect(_on_player_hover_not_scale.bind(skip))
		skip.pressed.connect(_on_player_deck_pressed.bind(skip))
	add_child(new_panel)



func chard_gold(peer_id,O_id):
	pass


func update_plus(what):
	var player_key = str(all_info_p_card["players"])
	var leader = str(all_info_p_card["central_lands"].keys()[0])
	var foor = str(all_info_p_card["central_lands"][leader].keys()[0])
	var land_mark = all_info_p_card["central_lands"][leader][foor]
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	var posi_land_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold").global_position
	var land_new = get_node("/root/main/scene_holder/game")
	
	if player_key == my_player_id:
		
		var card_button = get_node("/root/main/scene_holder/game/cal/built")
		#var card_button = hum_control.get_node("card")
		#card_button.pressed.disconnect(_on_player_deck_pressed)
		card_button.set_meta("card_name","hum")
		card_button.pressed.connect(open_and_close.bind(card_button))
		var panel = preload(player_land_panel_path)
		var new_panel = panel.instantiate()
		var l = get_node("/root/main/scene_holder/game/land")
		if l != null:
			new_panel = l
			
		else:
			panel = preload(player_land_panel_path)
			new_panel = panel.instantiate()
		
		var close = new_panel.get_node("close")
		close.set_meta("card_name","hum")
		close.pressed.connect(open_and_close.bind(close))
		#new_panel.position = penal_position
		#new_panel.rotation_degrees = rotation_i
		new_panel.set_meta("owner",player_key)
		#new_panel.name = str(next_player_id)
		land_new.add_child(new_panel)
		#new_panel.z_index = index
		new_panel.visible = false
		count_glod = 0
		hight_gold_count = 0
		for land_name in all_info_p_card["show_central_lands"][foor]:
			if land_name in land_mark:
				print("down:",land_name)
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,foor,"can",leader,what)
			else:
				create_card_buttons_land_mark(player_key,land_name,posi_land_new,0,foor,"not",leader,what)
		
		no_finit = 5
		notdraw = 0
		#card_button.queue_free()


func cal_card():
	var total = 0
	var count
	var left =[]
	var body = []
	var x_x
	var divi_s
	var divi_sence
	var cal = get_node("/root/main/scene_holder/game/cal/cal")
	var colabo = get_node("/root/main/scene_holder/game/cal/colabo")
	if cal != null:
			for child in cal.get_children():
					child.queue_free()
	if colabo != null:
			for child in colabo.get_children():
					child.queue_free()
	for playerHands_type in player_hand[my_player_id]:
		if playerHands_type == "asset":
			if player_hand[my_player_id]["%s"%playerHands_type] != {}:
				
				for no_card in player_hand[my_player_id]["%s"%playerHands_type]:
					var card_cen_control = player_hand[my_player_id]["%s"%playerHands_type][no_card]
					var card_name = card_cen_control.get_node("card").get_meta("card_name")
					var value = card_database.CARDS[card_name][0]
					if value == 1.0/2.0:
						left.append(1)
						body.append(2)
					elif value == 1.0/4.0:
						left.append(1)
						body.append(4)
					elif value == 3.0/4.0:
						left.append(3)
						body.append(4)
					elif value == 1.0/8.0:
						left.append(1)
						body.append(8)
						
	for i in range(left.size()):
			divi_s = preload(divi)
			divi_sence = divi_s.instantiate()
			
			var left_m = divi_sence.get_node("left/m")
			var left_x = divi_sence.get_node("left/x")
			var left_s = divi_sence.get_node("left/s")
			var body_m = divi_sence.get_node("body/m")
			var body_x = divi_sence.get_node("body/x")
			var body_s = divi_sence.get_node("body/s")
			left_m.text = str(left[i])
			body_m.text = str(body[i])
			left_x.queue_free()
			left_s.queue_free()
			body_x.queue_free()
			body_s.queue_free()
			colabo.add_child(divi_sence)
			
			var l = Label.new()
			if body.size()>1:
				if i != left.size()-1:
					l.text = "+"
					l.add_theme_color_override("font_color", Color.WHITE)
					l.add_theme_font_size_override("font_size", 24)
					colabo.add_child(l)
			
	if body.size()>1:
		x_x = 0
		for num in body:
			if num > x_x:
				x_x = num
		
		
		for i in range(left.size()):
			divi_s = preload(divi)
			divi_sence = divi_s.instantiate()
			var what_x = x_x/body[i]
			if what_x != 1:
				var left_m = divi_sence.get_node("left/m")
				var left_x = divi_sence.get_node("left/x")
				var left_s = divi_sence.get_node("left/s")
				var body_m = divi_sence.get_node("body/m")
				var body_x = divi_sence.get_node("body/x")
				var body_s = divi_sence.get_node("body/s")
				left_m.text = str(left[i])
				left_s.text = str(what_x)
				body_m.text = str(body[i])
				body_s.text = str(what_x)
			else:
				var left_m = divi_sence.get_node("left/m")
				var left_x = divi_sence.get_node("left/x")
				var left_s = divi_sence.get_node("left/s")
				var body_m = divi_sence.get_node("body/m")
				var body_x = divi_sence.get_node("body/x")
				var body_s = divi_sence.get_node("body/s")
				left_m.text = str(left[i])
				body_m.text = str(body[i])
				left_x.queue_free()
				left_s.queue_free()
				body_x.queue_free()
				body_s.queue_free()
			
			cal.add_child(divi_sence)
			total = total + (left[i]*what_x)
			var l = Label.new()
			if i == left.size()-1:
				l.text = "="
			else:
				l.text = "+"
			l.add_theme_color_override("font_color", Color.WHITE)
			l.add_theme_font_size_override("font_size", 24)
			cal.add_child(l)
			
		divi_s = preload(divi)
		divi_sence = divi_s.instantiate()
		var left_m_f = divi_sence.get_node("left/m")
		var left_x_f = divi_sence.get_node("left/x")
		var left_s_f = divi_sence.get_node("left/s")
		var body_m_f = divi_sence.get_node("body/m")
		var body_x_f = divi_sence.get_node("body/x")
		var body_s_f = divi_sence.get_node("body/s")
		left_m_f.text = str(total)
		body_m_f.text = str(x_x)
		left_x_f.queue_free()
		left_s_f.queue_free()
		body_x_f.queue_free()
		body_s_f.queue_free()
		cal.add_child(divi_sence)
		var l = Label.new()
		var new = Label.new()
		l.text = "="
		l.add_theme_color_override("font_color", Color.WHITE)
		l.add_theme_font_size_override("font_size", 24)
		new.text = str(float(float(total)/float(x_x)))
		new.add_theme_color_override("font_color", Color.WHITE)
		new.add_theme_font_size_override("font_size", 24)
		cal.add_child(l)
		cal.add_child(new)
		
	
	
	
func update_land():
	var player_key = all_info_p_card["players"].keys()[0]
	var leader = all_info_p_card["players"][player_key]["land"].keys()[0]
	var foor = all_info_p_card["players"][player_key]["land"][leader].keys()[0]
	var card_name = all_info_p_card["players"][player_key]["land"][leader][foor]
	var score = int(all_info_p_card["players"][player_key]["score"])
	
	var card_button
	var postion_ld_size = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).size
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	if player_key == my_player_id:
		card_button = get_node("/root/main/scene_holder/game/land/land/"+str(card_name)+"/"+str(player_key)+"_land_"+str(card_name))
		
		card_button.get_parent().remove_child(card_button)
		$cards.add_child(card_button)
		var plus = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+str("_plus"))
		plus.queue_free()
		land_s = false
		var cname = card_button.get_meta("card_name",card_button)
		var land_new = get_node("/root/main/scene_holder/game/land")
		player_land[player_key][player_land[player_key].size() + 1] = card_button
		
		var deck_posi
		#posi = Vector2(5,5)
		card_button.position = posi
		var O_index = player_orders_new.find(player_key)
		deck_posi = player_deck_position[O_index]
			
		
		
		land_new.queue_free()
		
		card_button.disabled = true
		
		card_button.z_index = 1
		#print(player_hand[peer_id])
		#print(card_button.z_index)
		#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
		#black_gold.visible = false
		land_new.visible = false
		player_turn_num += 1
		no_finit = 1
		card_button.get_node("AnimationPlayer").play("build")
		card_button.get_node("score/Label").text = str(score)
		card_button.get_node("score").visible = true
	else:
		
		var w_index = player_orders_new.find(player_key)
		
		if w_index == 1:
			if num_p == 2:
				posi -= Vector2(0,postion_ld_size.y )
				posi -= Vector2(postion_ld_size.x ,0)
			else:
				posi -= Vector2(0,postion_ld_size.y )
				
		elif w_index == 2:
			if num_p == 3:
				posi -= Vector2(postion_ld_size.x ,0)
				
			elif num_p == 4:
				posi -= Vector2(0,postion_ld_size.y)
				posi -= Vector2(postion_ld_size.x ,0)
		elif w_index == 3:
			posi -= Vector2(postion_ld_size.x ,0)
			
			
		count_glod = 0
		hight_gold_count = 0
		create_card_buttons_land_mark(player_key,card_name,posi,0,foor,"can",leader,"not")
		card_button = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+"_land_"+str(card_name))
		card_button.disabled = true
		player_land[player_key][player_land[player_key].size() + 1] = card_button
		card_button.position = posi
		card_button.z_index = 1
		card_button.get_node("AnimationPlayer").play("build")
		card_button.get_node("score/Label").text = str(score)
		card_button.get_node("score").visible = true
		
		
		

		#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
		#black_gold.visible = false
		player_turn_num += 1
		no_finit = 1
	card_button.gui_input.connect(_on_gui_input.bind(card_button))
	card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
	card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
	card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
	card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
	#update(0)
	await card_button.get_node("AnimationPlayer").animation_finished

func update_gold_fix(type):
	var game = get_node("/root/main/scene_holder/game")
	var intgot_sence = preload(ingot)
	var intgot_sence_new = intgot_sence.instantiate()
	for player_key in all_info_p_card["players"]:
		var who = all_info_p_card["players"][player_key]
		game.add_child(intgot_sence_new)
		var anvi_card = intgot_sence_new.get_node("anvi/card")
		var anime = intgot_sence_new.get_node("AnimationPlayer")
		var anime2 = game.get_node("AnimationPlayer")
		anime.play("drop")
		await anime.animation_finished
		anime2.play("shak")
		var posi = anvi_card.global_position
		
		var card_control
		var card_button
		
		var card_name
		if type == "asset":
			card_name = "asset_gold"
		elif type == "science":
			card_name = "science_gold"
		
		for no in player_hand[who]["%s"%type]:
			card_control = player_hand[who]["%s"%type][no]
			card_button = card_control.get_node("card")
			var n_c = card_button.get_meta("card_name",card_button)
			if n_c == card_name:
				player_hand[who]["%s"%type].erase(no)
				break
	
		card_control.name = str(who) +"_gold"
		card_button.set_meta("owner",who)
		
		
		
		card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
		
		var tween = create_tween()
		tween.tween_property(card_control, "global_position", posi, 0.5)  # 0.5 วินาที
		card_button.z_index = 2
		
		
		
		if who == my_player_id:
			var panel = preload(player_gold_panel_path)
			var new_panel = panel.instantiate()
			new_panel.set_meta("owner",player_key)
			game.add_child(new_panel)
			card_button.pressed.disconnect(_on_player_deck_pressed)
			card_button.pressed.connect(open_and_close.bind(card_button))
			var close = new_panel.get_node("close")
			close.set_meta("card_name","gold")
			close.pressed.connect(open_and_close.bind(close))
			#new_panel.z_index = index
			new_panel.visible = true
			count_glod = 0
			hight_gold_count = 0
			
			if card_button.get_meta("card_name",card_button) == "science_gold":
				card_name = science_gold_var
			elif card_button.get_meta("card_name",card_button) == "asset_gold":
				card_name = asset_gold_var
			for i in range(card_name.size()):
				var card_name_name = card_name[i]
				create_card_buttons_gold(player_key,who,card_name_name,game.get_node("golden/HBoxContainer"),0,i)
			var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
			var card_cen
			if card_cen_control != null:
				card_cen = card_cen_control.get_node("card")
				var highlight = card_cen.get_node("hi_like")
				card_cen.disabled = true
				highlight.play("RESET")
			
			for no_p in player_orders_new:
				card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
				
				
				if card_cen_control != null:
					card_cen = card_cen_control.get_node("card")
					var highlight = card_cen.get_node("hi_like")
					card_cen.disabled = true
					highlight.play("RESET")
		else:
			card_button.disabled = true
		card_control.rotation_degrees = 0
	
	
func update_gold():
	var card_button
	var card_control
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
						var game = get_node("/root/main/scene_holder/game")
						var intgot_sence = preload(ingot)
						var intgot_sence_new = intgot_sence.instantiate()
						game.add_child(intgot_sence_new)
						var anvi_card = intgot_sence_new.get_node("anvi/card")
						var anime = intgot_sence_new.get_node("AnimationPlayer")
						var anime2 = game.get_node("AnimationPlayer")
						anime.play("drop")
						await anime.animation_finished
						anime2.play("shak")
						var posi = anvi_card.global_position
						var posi_gold_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold").global_position
						var gold_new = get_node("/root/main/scene_holder/game/" +str(player_key)+"/gold")
						card_control = get_node("/root/main/scene_holder/game/cards/"+str(form))
						card_button = card_control.get_node("card")
						card_control.name = str(form) +"_gold"
						
						var w_index = player_orders_new.find(player_key)
						
						var new_count = card_button.get_node("count_deck")
						
						
						new_count.visible = false
						var new_moew_c = card_button.get_node("moew_click")
						new_moew_c.visible = false
						
						
						var tween = create_tween()
						tween.tween_property(card_control, "global_position", posi, 0.5)  # 0.5 วินาที
						var gold_panel = get_node("/root/main/scene_holder/game/" +str(player_key))
						card_button.z_index = 2
						var name = card_button.get_meta("card_name",card_button)
						#index = index+1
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
							game.add_child(new_panel)
							card_button.pressed.disconnect(_on_player_deck_pressed)
							card_button.pressed.connect(open_and_close.bind(card_button))
							var close = new_panel.get_node("close")
							close.set_meta("card_name","gold")
							close.pressed.connect(open_and_close.bind(close))
							#new_panel.z_index = index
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
								create_card_buttons_gold(player_key,form,card_name_name,game.get_node("golden/HBoxContainer"),0,i)
							no_finit = 2
							var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
							var card_cen
							if card_cen_control != null:
								card_cen = card_cen_control.get_node("card")
								var highlight = card_cen.get_node("hi_like")
								card_cen.disabled = true
								highlight.play("RESET")
							
							for no_p in player_orders_new:
								card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
								
								
								if card_cen_control != null:
									card_cen = card_cen_control.get_node("card")
									var highlight = card_cen.get_node("hi_like")
									card_cen.disabled = true
									highlight.play("RESET")
						else:
							card_button.disabled = true
						card_control.rotation_degrees = 0
						
						
						
						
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
	var game = get_node("/root/main/scene_holder/game")
	var O_index
	var deck_posi
	var card_button
	var card_control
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
						var name_card = player_hand_key[no_card].get_node("card").get_meta("card_name")
						#var name_card = player_hand[player_key]["%s"%playerHands_type][n_card].get_meta("card_name")
						
						if no_card not in playerHands_type_key:
							#var card_in_hand = playerHands_type_key[no_card].keys()
							#var form = playerHands_type_key[no_card][card_in_hand[0]]
							var card_dis = get_node("/root/main/scene_holder/game/cards/"+str(player_key)+"_"+str(no_card))
							print("❌", no_card)
							await out_hand(player_key,player_key,no_card)
						else:
							var name_card_old = player_hand_key[no_card].get_node("card").get_meta("card_name")
							player_hand_key[no_card].get_node("card").set_meta("left",all_info_p_card["players"][player_key]["player_hand"][playerHands_type][no_card][name_card_old][1])
			for playerHands_type in all_info_p_card["players"][player_key]["player_hand"]:
				var playerHands_type_key = all_info_p_card["players"][player_key]["player_hand"][playerHands_type] #ใหม่
				var player_hand_key = player_hand[player_key]["%s"%playerHands_type] #เก่า
				#ตรวจใหม่ในเก่า
				for card_in_hand_no in playerHands_type_key:
					#var numcard = playerHands_type_key[card_in_hand_no]
					var card_in_hand = playerHands_type_key[card_in_hand_no].keys()
					var form = playerHands_type_key[card_in_hand_no][card_in_hand[0]][0]
					print("❌❌❌ key:",player_hand[player_key])
					print("❌❌❌ key:",player_hand_key)
					print("❌❌❌ key:",player_hand_key.keys())
					if card_in_hand_no not in player_hand_key.keys():
						if Stage == 1:
							card_control = get_node("/root/main/scene_holder/game/cards/"+str(form)+"_gold")
							if card_control != null:
								card_button = card_control.get_node("card")
								card_button.pressed.disconnect(open_and_close)
								card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
						else:
							card_control = get_node("/root/main/scene_holder/game/cards/"+str(form))
							card_button = card_control.get_node("card")
						var gold_cout
						if card_control == null:
							var card = preload(card_scenes)
							card_control = card.instantiate()
							card_button = card_control.get_node("card")
							card_button.get_node("AnimationPlayer").play("RESET")
							var type = card_database.CARDS[card_in_hand[0]][1]
							gold_cout = 1
							card_button.set_meta("card_name",card_in_hand[0])
							card_button.set_meta("owner",form)
							card_button.set_meta("type",type)
							card_button.pressed.disconnect(open_and_close)
							card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
							
							$cards.add_child(card_control)
							#await card_control.tree_entered
							var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel3").global_position
							posi -= Vector2(0,200)
							card_control.position = posi
						player_hand[player_key]["%s"%playerHands_type][card_in_hand_no] = card_control
						card_control.name = str(str(player_key)+"_"+str(card_in_hand_no))
						card_button.set_meta("no_card",card_in_hand_no)
						print("❌", player_hand[player_key])
						print("❌❌❌:stage:", Stage)
						if Stage == 1:
							var ingot = get_node("/root/main/scene_holder/game/Ingot")
							var anime = card_button.get_node("AnimationPlayer")
							if player_key == my_player_id:
								var gold_node = get_node("/root/main/scene_holder/game/golden")
								if gold_node != null:
									gold_node.queue_free()
							
							var texture_path = card_texture_path + card_in_hand[0] + ".png"
							if gold_cout != 1:
								anime.play("build")
								await get_tree().create_timer(0.965).timeout
							card_button.texture_normal = load(texture_path)
							print("❌❌❌❌❌❌❌❌❌:anime:")
							await anime.animation_finished
							if ingot != null:
								ingot.queue_free()
							#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
							#black_gold.visible = false
							card_button.set_meta("card_name",card_in_hand[0])
							
						var high = card_button.get_node("hi_like")
						high.play("RESET")
						var name_card_old = card_button.get_meta("card_name")
						card_button.set_meta("left",all_info_p_card["players"][player_key]["player_hand"][playerHands_type][card_in_hand_no][name_card_old][1])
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
											
											
						await update_hand(player_key,form,card_control)
						
		
		if all_info_p_card.has("moew"):
			var moew
			var moew_c = get_node("/root/main/scene_holder/game/cards/0/card/moew_click")
			for player in player_orders_new:
				if all_info_p_card["moew"] == player:
					moew = get_node("/root/main/scene_holder/game/"+str(player)+"/HBoxContainer2/Panel5/cat")
					if moew.visible != true:
						moew.get_node("AnimationPlayer").play("fade_come")
						moew.get_node("AnimationPlayer").animation_finished
					var card_cen_control = get_node("/root/main/scene_holder/game/cards/0")
					#var card_cen = card_cen_control.get_node("card")
					print("heyeyeye: ",my_player_id)
					
					if card_cen_control != null: 
						
						if player == my_player_id:
							print("❌❌❌heyeyeye: ",player)
							moew_can = "can"
							
					
				else:
					moew = get_node("/root/main/scene_holder/game/"+str(player)+"/HBoxContainer2/Panel5/cat")
					if moew.visible != false:
						moew.get_node("AnimationPlayer").play("fade_out")
					
					var card_cen_control = get_node("/root/main/scene_holder/game/cards/0")
					
					if card_cen_control != null:
						var card_cen = card_cen_control.get_node("card")
						var texture_path = card_texture_path + "black_card.png"
						card_cen.texture_normal = load(texture_path)
					if player == my_player_id:
						moew_can = "not"
				print("❌❌❌❌heyeyeye: ",player)
				print("❌❌❌❌❌heyeyeye: ",moew_can)
				
	var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
	var card_cen
	if card_cen_control != null:
		card_cen = card_cen_control.get_node("card")
		var highlight = card_cen.get_node("hi_like")
		card_cen.disabled = true
		highlight.play("RESET")
	
	for no_p in player_orders_new:
		card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
		
		
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			var highlight = card_cen.get_node("hi_like")
			card_cen.disabled = true
			highlight.play("RESET")

func open_deck():
	var player_key = all_info_p_card["players"]
	print("❌❌❌❌p:",player_key)
	if player_key == my_player_id:
		var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
		var card_cen
		print("❌❌❌❌key")
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			print("❌❌❌❌open")
			var highlight = card_cen.get_node("hi_like")
			card_cen.disabled = false
			highlight.play("hi")
		var w_index = player_orders_new.find(player_key)
		var next_player = (w_index + 1) % num_p
		
		card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(player_key))
		
		
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			var highlight = card_cen.get_node("hi_like")
			card_cen.disabled = false
			highlight.play("hi")
		card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(player_orders_new[next_player]))
		
		
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			var highlight = card_cen.get_node("hi_like")
			card_cen.disabled = false
			highlight.play("hi")


func open_cen_deck():
	var player_key = all_info_p_card["players"]
	print("❌❌❌❌p:",player_key)
	if player_key == my_player_id:
		var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
		var card_cen
		print("❌❌❌❌key")
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			print("❌❌❌❌open")
			var highlight = card_cen.get_node("hi_like")
			card_cen.disabled = false
			highlight.play("hi")
		var w_index = player_orders_new.find(player_key)
		var next_player = (w_index + 1) % num_p
		
			
			
			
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
	$nofy/Label.text = "สงคราม"
	var horn = preload("res://asset/game_page/horn.png")
	$nofy/Panel.set_texture(horn)
	$nofy/Panel.visible = true
	$nofy.visible = true
	$nofy/war.play()
	await get_tree().create_timer(4).timeout
	$nofy.visible = false
	$nofy/Panel.visible = false
	await tick("war_time")
	for player_key in all_info_p_card.players:
		
		if all_info_p_card["players"][player_key].has("player_warScore"):
			var score = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score")
			var num = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score/num")
			#score.visible = true
			num.visible = true
			
			num = num.get_node("Label")
			num.text = str(all_info_p_card["players"][player_key]["player_warScore"])
			player_warScore[player_key] = all_info_p_card["players"][player_key]["player_warScore"]



func chose_discard():
	var player_key = all_info_p_card
	var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
	var card_cen
	if card_cen_control != null:
		card_cen = card_cen_control.get_node("card")
		card_cen.disabled = true
	
	for no_p in player_orders_new:
		card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
		
		if card_cen_control != null:
			
			card_cen = card_cen_control.get_node("card")
			card_cen.disabled = true
			if not card_cen.pressed.is_connected(_on_player_deck_pressed):
				card_cen.pressed.connect(_on_player_deck_pressed.bind(card_cen))
				
				
	print("chose❌")
	if player_key == my_player_id:
		print("chose❌")
		for type in player_hand[player_key]:
			print("chose❌❌❌")
			for card_no in player_hand[player_key][type]:
				var card_control = player_hand[player_key][type][card_no]
				var card_button = card_control.get_node("card")
				print("chose❌❌❌❌")
				var high = card_button.get_node("hi_like")
				high.play("hi")
				card_button.disabled = false
				
func draw_left_right():
	var player_key = all_info_p_card["players"]
	if player_key == my_player_id:
		var card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(0))
		var card_cen
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			card_cen.disabled = true
		
		for no_p in player_orders_new:
			card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(no_p))
			
			if card_cen_control != null:
				card_cen = card_cen_control.get_node("card")
				card_cen.disabled = true
		
		#if player_key == my_player_id:
			#var no = all_info_p_card["players"][player_key]
			#out_hand(player_key,player_key,no)
			#for type in player_hand[player_key]:
				#for card_no in player_hand[player_key][type]:
					#var card_control = player_hand[player_key][type][card_no]
					#var card_button = card_control.get_node("card")
					#var high = card_button.get_node("highlight")
					#high.visible = false
					#card_button.disabled = true
		
		
		for type in player_hand[player_key]:
			print("chose❌❌❌")
			if player_hand[player_key][type].size() > 0:
				for card_no in player_hand[player_key][type]:
					var card_control = player_hand[player_key][type][card_no]
					var card_button = card_control.get_node("card")
					print("chose❌❌❌❌")
					var high = card_button.get_node("hi_like")
					high.play("RESET")
					card_button.disabled = true
				
				
		var w_index = player_orders_new.find(player_key)
		var next_player = (w_index + 1) % num_p
		card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(player_key))
		
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			var high = card_cen.get_node("hi_like")
			high.play("hi")
			card_cen.disabled = false
		card_cen_control = get_node("/root/main/scene_holder/game/cards/"+str(player_orders_new[next_player]))
		
		if card_cen_control != null:
			card_cen = card_cen_control.get_node("card")
			var high = card_cen.get_node("hi_like")
			high.play("hi")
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
			var high = token_button.get_node("hi_like")
			var parent2 = token_button.get_parent()
			parent2.move_child(token_button, parent2.get_child_count() - 1)
			token_button.disabled = false
			high.play("hi")
		no_finit = 3


func landmark(what):
	var player_key
	if what == "can":
		player_key = all_info_p_card.players
		land_s = true
	elif what == "not":
		player_key = my_player_id
	#var black_gold = get_node("/root/main/scene_holder/game/cards/TextureButton")
	#black_gold.visible = true
	#var parent = black_gold.get_parent()
	#parent.move_child(black_gold, parent.get_child_count() - 1)
	if (player_land[player_key].size() == 4):
		return
		
	
	var wird = 100
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer/Panel"+str(player_land[player_key].size() + 1)).global_position
	#posi += Vector2(5,5)
	if player_key == my_player_id:
		var hum
		var hum_control
		var card_button
		var hum_like
		var plus = get_node("/root/main/scene_holder/game/cards/"+str(my_player_id)+str("_plus"))
		if plus != null:
			hum_control = plus
			card_button = hum_control.get_node("card")
			hum_like = card_button.get_node("hi_like")
			
		else:
			
			hum = preload(hummer)
			hum_control = hum.instantiate()
			card_button = hum_control.get_node("card")
			hum_like = card_button.get_node("hi_like")
			$cards.add_child(hum_control)
		hum_like.play("hi")
		
		if what == "can":
			card_button.pressed.disconnect(_on_player_pressed_hum)
			card_button.pressed.connect(_on_player_deck_pressed.bind(card_button))
			
		elif what == "not":
			card_button.pressed.connect(open_and_close.bind(card_button))
			var close = get_node("/root/main/scene_holder/game/cal/close")
			close.set_meta("card_name","plus")
			close.pressed.connect(open_and_close.bind(close))
		
		index = index + 1
		
		#card_button.scale = Vector2(0.8,0.8)
		card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
		card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
		
		card_button.set_meta("card_name","plus")
		card_button.set_meta("owner",player_key)
		card_button.set_meta("type","plus")
		card_button.set_meta("value",0)
		card_button.set_meta("no",0)
		if not card_button.is_connected("pressed", Callable(Sfx, "play")):
			card_button.pressed.connect(func(): Sfx.play("ui_click", -10.0))
		hum_control.name = str(str(player_key)+"_plus")
		#card_button.custom_minimum_size = Vector2(100, 159)  # กำหนดขนาดปุ่มการ์ด
		#card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวนอน
		#card_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # ปรับการย่อขยายแนวตั้ง
		card_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		hum_control.position = posi
		hum_control.z_index = 1
		no_finit = 4
		var min = card_button.size / 2 
		card_button.pivot_offset = min
	else:
		no_finit = 0



func update_hand(peer_id,O_id,card_control):
	var card_button = card_control.get_node("card")
	var count = card_button.get_node("count_deck")
	var meow = card_button.get_node("moew_click")
	count.visible = false
	meow.visible = false
	_on_player_hover_not_scale(card_button)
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
			
		_on_player_hover_not_scale(player_hand[peer_id]["%s"%type][j].get_node("card"))
		var tween = create_tween()
		#index = index+1
		player_hand[peer_id]["%s"%type][j].get_node("card").z_index = i + 2
		player_hand[peer_id]["%s"%type][j].rotation_degrees = penal_rotation[w_index]
		var card = player_hand[peer_id]["%s"%type][j]
		var parent = card.get_parent()
		parent.move_child(card, parent.get_child_count() - 1)
		if i == key.size()-1:
			var next_index = (w_index + 1) % num_p  # หา index ของผู้เล่นถัดไป
			var next_player_id = player_orders_new[next_index]  # ดึง player_id ของผู้เล่นถัดไป
			
			#var anime = player_hand[peer_id]["%s"%type][j].get_node("card").get_node("AnimationPlayer")
			#print("❌❌❌:draw_right:", next_player_id)
			#if O_id == peer_id:
				#anime.play("draw_left")
				#print("❌❌❌:draw_left:", peer_id)
			#elif O_id == next_player_id:
				#anime.play("draw_right")
				#print("❌❌❌:draw_right:", next_player_id)
			#elif O_id == str(0):
				#anime.play("draw_cen")
				#print("❌❌❌:draw_cen:", O_id)
		
		#await anime.animation_finished
		if i == key.size()-1:
			if O_id == str(0):
				var tween2 = create_tween()
				var texture_path = card_texture_path + name + ".png"
				tween2.tween_property(card_button, "scale", Vector2(0,1), 0.1)
				tween2.connect("finished", Callable(self, "_on_tween_finished").bind(card_button,texture_path))
		tween.tween_property(player_hand[peer_id]["%s"%type][j], "global_position", posi_O, 0.5)  # 0.5 วินาที
		if i == key.size()-1:
			await tween.finished 
		
	
	
		
	print("❌❌❌:dis:", old_discard.size())
	if old_discard.size() > 0:
		var new_old_discard = old_discard.duplicate()
		
		if new_old_discard.size() == 1:
			new_old_discard[0].z_index = 1
			#new_old_discard[0].mouse_entered.disconnect(_on_player_hover)
			#new_old_discard[0].mouse_exited.disconnect(_on_player_not_hover)
			#new_old_discard[0].mouse_entered.disconnect(_on_player_hover_scale)
			#new_old_discard[0].mouse_exited.disconnect(_on_player_hover_not_scale)
			
		for card in range(new_old_discard.size()-1):
			print("❌❌❌:new_old_discard:", new_old_discard)
			#new_old_discard[card+1].mouse_entered.disconnect(_on_player_hover)
			#new_old_discard[card+1].mouse_exited.disconnect(_on_player_not_hover)
			#new_old_discard[card+1].mouse_entered.disconnect(_on_player_hover_scale)
			#new_old_discard[card+1].mouse_exited.disconnect(_on_player_hover_not_scale)
			old_discard.erase(new_old_discard[card])
			new_old_discard[card].queue_free()
	if card_button not in old_discard:
		card_button.gui_input.connect(_on_gui_input.bind(card_button))
		card_button.mouse_entered.connect(_on_player_hover.bind(card_button))
		card_button.mouse_exited.connect(_on_player_not_hover.bind(card_button))
		card_button.mouse_entered.connect(_on_player_hover_scale.bind(card_button))
		card_button.mouse_exited.connect(_on_player_hover_not_scale.bind(card_button))
	print("❌❌❌:disf:", old_discard)
	#check_bar()


func update_token(state):
	var token_button
	var player_key = all_info_p_card["players"].keys()[1]
	var no = int(all_info_p_card["players"][player_key]["token"])
	
	if all_info_p_card.has("count_token"):
			var new_count_deck = get_node("/root/main/scene_holder/game/cards/4/count_deck/count")
			if new_count_deck != null:
				new_count_deck.text = str(int(all_info_p_card["count_token"]))
	
	token_button = center_token["central_token"][no]
	#if center_token["central_token"].size() < 3:
		#var token_key = center_token["central_token"].keys()
		#token_button = center_token["central_token"][token_key[no - 1]]
	#else:
		#token_button = center_token["central_token"][no]
	center_token["central_token"].erase(no)
	player_token[player_key].append(token_button)
	
	token_button.name = str(player_key)+"_token_"+str(player_token[player_key].size())
	var token_name = token_button.get_meta("card_name",token_button)
	
	
	#card_button.disabled = true
	var posi = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/token").global_position
	if no == 4:
		token_name = token_button.get_meta("card_name",token_button)
		var new_count = token_button.get_node("count_deck")
		new_count.visible = false
		var tween2 = create_tween()
		var texture_path = card_texture_path + "token/" + token_name + ".png"
		tween2.tween_property(token_button, "scale", Vector2(0,1), 0.1)
		#tween2.connect("finished", Callable(self, "_on_tween_finished").bind(token_button,texture_path))
		token_button.gui_input.connect(_on_gui_input.bind(token_button))
		token_button.mouse_entered.connect(_on_player_hover.bind(token_button))
		token_button.mouse_exited.connect(_on_player_not_hover.bind(token_button))
		await tween2.finished
		tween2 = create_tween()
		token_button.texture_normal = load(texture_path)
		tween2.tween_property(token_button, "scale", Vector2(1,1), 0.1)
		await tween2.finished
	
	var tween = create_tween()
	var tween3 = create_tween()
	token_button.z_index = 2
	var button = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/box")
	var anima = button.get_node("tick/box")
	#button.texture_normal = load(texture_path1)
	anima.play("bos_s")
	tween.tween_property(token_button, "global_position", posi, 0.5)  # 0.5 วินาที
	tween3.tween_property(token_button, "scale", Vector2(0.4,0.4), 0.5)  # 0.5 วินาที
	await tween.finished
	await tween3.finished  
	anima.play("close_b")
	
	#button.texture_normal = load(texture_path1)
	
	
	index = index+1
	var high = token_button.get_node("hi_like")
	token_button.disabled = true
	high.play("RESET")
	token_button.visible = false
	token_button.scale = Vector2(1,1)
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
				var new_count_deck = token_button.get_node("count_deck")
				
				new_count_deck.visible = false
				tween = create_tween()
				tween.tween_property(token_button, "global_position", new_position_token, 0.5)
			
			create_token_buttons(4,1)
		else:
			var size_t = center_token["central_token"].size() + 1
			for no_token in range(center_token["central_token"].size() + 1  - no):
				token_button = center_token["central_token"][no_token + no + 1]
				
				token_name = token_button.get_meta("card_name",token_button)
				center_token["central_token"][no_token + no] = token_button
				token_button.name = str(no_token + no)
				token_button.set_meta("Stage",no_token + no)
			
			center_token["central_token"].erase(size_t)
			print("size_cen_token:",center_token["central_token"])
			print("size_cen_token:",center_token["central_token"].size())
			for j in range(center_token["central_token"].size()):
				var new_position_token = position_token
				new_position_token += Vector2(100+(100*j),0)
				token_button = center_token["central_token"][j+1]
				var new_count_deck = token_button.get_node("count_deck")
				
				new_count_deck.visible = false
				tween = create_tween()
				tween.tween_property(token_button, "global_position", new_position_token, 0.5)
				
				
			create_token_buttons(no,1)
		for j in center_token["central_token"]:
			token_button = center_token["central_token"][j]
			high = token_button.get_node("hi_like")
			token_button.disabled = true
			high.play("RESET")
		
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
	var card_control
	card_control = get_node("/root/main/scene_holder/game/cards/"+str(peer_id)+"_"+str(no))
	card_button = card_control.get_node("card")
	var high = card_button.get_node("hi_like")
	high.play("RESET")
	card_button.disabled = true
	old_discard.append(card_control)
	var type = card_button.get_meta("type")
	var posi = get_node("/root/main/scene_holder/game/" +str(peer_id)+"/HBoxContainer2/"+str(type)).global_position
	discard_slot = get_node("/root/main/scene_holder/game/discard_slot").global_position
	
	var tween = create_tween()
	card_control.rotation_degrees = 0
	tween.tween_property(card_control, "global_position", discard_slot, 0.5)  # 0.5 วินาที
	
	print("aaaa:",card_button)
	
	player_hand[peer_id]["%s"%type].erase(no)
	await tween.finished 
	card_button.z_index = 1
	await update_hand(peer_id,O_id,card_control)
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
	if focus == true:
		return
	var moew_c = get_node("/root/main/scene_holder/game/cards/0/card/moew_click")
	if moew_c != null:
		moew_c.visible = false
	var skip = get_node("/root/main/scene_holder/game/" +str(my_player_id)+"/skip")
	if skip.visible == true:
		skip.visible = false
	moew_click_cout = 0
	var card_cen_control = get_node("/root/main/scene_holder/game/cards/0")
	var card_cen
	if card_cen_control != null:
		card_cen = card_cen_control.get_node("card")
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
	



func check_bar():
	var total = 0
	var count
	for playerHands_type in player_hand[my_player_id]:
		if playerHands_type == "asset":
			if player_hand[my_player_id]["%s"%playerHands_type] != {}:
				for no_card in player_hand[my_player_id]["%s"%playerHands_type]:
					var card_cen_control = player_hand[my_player_id]["%s"%playerHands_type][no_card]
					var card_name = card_cen_control.get_node("card").get_meta("card_name")
					var value = card_database.CARDS[card_name][0]
					total = total + value
	
	count = total/(1.0/8.0)
	if count > 8.0:
		count = 8.0
	var pro = get_node("/root/main/scene_holder/game/" +str(my_player_id)+"/bar/progate")
	pro.size.x = count*12.75
	
func _on_player_pressed_hum():
	var pop = get_node("/root/main/scene_holder/game/popup")
	pop.visible = true
	
func _on_player_hover_scale(card_button: TextureButton):
	print("❌❌❌❌❌❌❌❌_on_player__scale:")
	card_button.scale += Vector2(0.2,0.2)
	
func _on_player_hover_not_scale(card_button: TextureButton):
	var type = card_button.get_meta("type")
	card_button.scale = Vector2(1,1)
	#if type == "land" :
		#card_button.scale = Vector2(0.8,0.8)
	#else:
		


	
func _on_player_hover(card_button: TextureButton):
	var my_log_panel = get_node("/root/main/scene_holder/game/log")
	for child in my_log_panel.get_children():
		child.queue_free()
	var _size
	var log_info_panel = preload(log_info)
	var new_log_info_panel = log_info_panel.instantiate()
	var log = get_node("/root/main/scene_holder/game/log")
	var type = card_button.get_meta("type",card_button)
	var posi
	var rotation_card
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
		posi = card_button.global_position
		rotation_card = card_button.rotation_degrees
		_size = card_button.size
		
	elif type == "token":
		var what = card_button.get_meta("what",card_button)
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
		_size = card_button.size
		if str(what) == "box":
			
			print("box")
			posi = card_button.get_screen_position()
		else:
			posi = card_button.global_position
		
		rotation_card = card_button.rotation_degrees
		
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
		posi = card_button.global_position
		rotation_card = card_button.rotation_degrees
		_size = card_button.size
	elif type == "war":
		var card_name = "war"
		var what = card_button.get_meta("what",card_button)
		var log_name = new_log_info_panel.get_node("VBoxContainer/name")
		var ability_text = new_log_info_panel.get_node("VBoxContainer/ability_text")
		var description_text = new_log_info_panel.get_node("VBoxContainer/description_text")
		var card_name_new = all_in_box.war[card_name][0]
		var ability = all_in_box.war[card_name][1]
		var description = all_in_box.war[card_name][2]
		log_name.text = str(card_name_new)
		ability_text.text = str(ability)
		description_text.text = str(description)
		if str(what) == "box":
			
			print("box")
			posi = card_button.get_screen_position()
		else:
			posi = card_button.global_position
		
		rotation_card = card_button.rotation_degrees
		_size = card_button.size
		
	else:
		var card_name = card_button.get_meta("card_name",card_button)
		var left = card_button.get_meta("left",card_button)
		var what = card_button.get_meta("what",card_button)
		var value = card_database.CARDS[card_name][0]
		_size = card_button.size
		
		var log_name = new_log_info_panel.get_node("VBoxContainer/name")
		var ability_text = new_log_info_panel.get_node("VBoxContainer/ability_text")
		var description_text = new_log_info_panel.get_node("VBoxContainer/description_text")
		var card_name_new = all_in_box.CARDS_INFO[card_name][0]
		var ability = all_in_box.CARDS_INFO[card_name][1]
		var description = all_in_box.CARDS_INFO[card_name][2]
		log_name.text = str(card_name_new)
		if (card_name == "asset_3" || card_name == "science_3"):
			ability_text.text = str(ability) + "(Can Use "+str(left)+" Time)"
		else:
			ability_text.text = str(ability)
		description_text.text = str(description)
		if str(what) == "gold":
			posi = card_button.global_position
		elif str(what) == "box":
			
			print("box")
			posi = card_button.get_screen_position()
		else:
			posi = card_button.get_parent().global_position
		rotation_card = card_button.get_parent().rotation_degrees
	#await get_tree().process_frame
	var size_info = new_log_info_panel.get_node("VBoxContainer").size
	#new_log_info_panel.size = Vector2(size_info.x+100,size_info.y+128)
	#await get_tree().process_frame
	#new_log_info_panel.reset_size()
	var log_size = new_log_info_panel.size
	var screen_size = get_viewport().get_visible_rect().size
	print("roto:",rotation_card)
	print("screen_size:",screen_size)
	print("posi:",posi)
	print("size:",size_info)
	print("log",log_size)
	if rotation_card == 0.0:
		posi += Vector2(_size.x,0)
		posi -= Vector2(0,200)
		posi.x = clamp(posi.x, 0, screen_size.x - log_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - log_size.y)
		print("new::",posi)
	elif rotation_card == 90:
		posi += Vector2(_size.y,0)
		posi.x = clamp(posi.x, 0, screen_size.x - log_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - log_size.y)
	elif rotation_card == 180:
		posi -= Vector2(0,_size.y)
		posi.x = clamp(posi.x, 0, screen_size.x - log_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - log_size.y)
	elif rotation_card == 270:
		posi += Vector2(_size.x,0)
		posi.x = clamp(posi.x, 0, screen_size.x - log_size.x)
		posi.y = clamp(posi.y, 0, screen_size.y - log_size.y)
	new_log_info_panel.position = posi



func _on_player_not_hover(card_button: TextureButton):
	print("focus::",focus)
	if focus == true:
		$TouchScreenButton.visible = false
		$TouchScreenButton.visible = true
		return
	var my_log_panel = get_node("/root/main/scene_holder/game/log")
	if my_log_panel != null:
		for child in my_log_panel.get_children():
				child.queue_free()
	
	
func _on_player_moew_pressed():
	var texture_path
	var card_control = get_node("/root/main/scene_holder/game/cards/0")
	var card_button = card_control.get_node("card")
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
	var close
	close = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/box/cross")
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
			var c = get_node("/root/main/scene_holder/game/" +str(p)+"/HBoxContainer2/Panel5/box/cross")
			c.visible = false
			Sfx.play("box_open", -20.0)
			button.button_pressed = false
			
			
	ignore_toggle = true
	if toggled_on:
		
		Sfx.play("box_open", -10.0)
		var box_s = preload(box_scenes)
		var pop_box = box_s.instantiate()
		box.add_child(pop_box)
		var count = 1
		var row = 1
		var new_box_s = pop_box.get_node("box")
		var vbox = new_box_s.get_node("VBoxContainer")
		var h_con = vbox.get_node("row1")
		
		close.visible = true
		if player_token.has(player_key):
			for token in player_token[player_key]:
				var old_token = h_con.get_node("token"+str(count))
				var idx = old_token.get_index()
				
				old_token.queue_free()
				
				var token_button = token.duplicate()
				token_button.visible = true
				token_button.mouse_entered.connect(_on_player_hover_scale.bind(token_button))
				token_button.mouse_exited.connect(_on_player_hover_not_scale.bind(token_button))
				token_button.gui_input.connect(_on_gui_input.bind(token_button))
				token_button.mouse_entered.connect(_on_player_hover.bind(token_button))
				token_button.mouse_exited.connect(_on_player_not_hover.bind(token_button))
				h_con.add_child(token_button)
				h_con.move_child(token_button, idx)
				token_button.z_as_relative = true
				token_button.set_meta("what","box")
				count = (count + 1)%4
				if count == 0:
					count = 1
					row = row + 1
					if row < 4:
						h_con = vbox.get_node("row"+str(row))
					elif row >= 4:
						var high_max = 100
						var hight
						var max = 50
						var ro = vbox.get_node("prototype").duplicate()
						ro.name = "row"+str(row)
						ro.visible = true
						vbox.add_child(ro)
						if (vbox.get_child_count() -1) * max > high_max:
							hight = min(max, high_max / ((vbox.get_child_count() -1) - 1))
						vbox.add_theme_constant_override("separation", vbox.get_theme_constant("separation") - hight)
						h_con = ro
					
		vbox = new_box_s.get_node("VBoxContainer2")
		h_con = vbox.get_node("row1")
		count = 1
		row = 1
		var score = get_node("/root/main/scene_holder/game/" +str(player_key)+"/HBoxContainer2/Panel5/score/num/Label")
		var score_war = int(score.text)
		for i in range(score_war):
			var old_war = h_con.get_node("war"+str(count))
			var texture_path = card_texture_path + "token/victory.png"
			old_war.set_meta("type","war")
			old_war.texture_normal = load(texture_path)
			var min = old_war.size / 2 
			old_war.pivot_offset = min
			old_war.mouse_entered.connect(_on_player_hover_scale.bind(old_war))
			old_war.mouse_exited.connect(_on_player_hover_not_scale.bind(old_war))
			old_war.gui_input.connect(_on_gui_input.bind(old_war))
			old_war.mouse_entered.connect(_on_player_hover.bind(old_war))
			old_war.mouse_exited.connect(_on_player_not_hover.bind(old_war))
			
			count = (count + 1)%4
			if count == 0:
				count = 1
				row = row + 1
				if row < 5:
						h_con = vbox.get_node("row"+str(row))
				elif row >= 5:
					var high_max = 100
					var hight
					var max = 50
					var ro = vbox.get_node("prototype").duplicate()
					ro.name = "row"+str(row)
					ro.visible = true
					vbox.add_child(ro)
					if (vbox.get_child_count() -1) * max > high_max:
						hight = min(max, high_max / ((vbox.get_child_count() -1) - 1))
					vbox.add_theme_constant_override("separation", vbox.get_theme_constant("separation") - hight)
					h_con = ro
		
	else:
		print("❌❌❌❌❌❌❌❌_on_player_notpressed_box:")
		close.visible = false
		if box != null:
			for child in box.get_children():
					child.queue_free()
	
	
	
			
func _on_endturn_pressed():
	var id_room = $"../lobby".my_room
	rpc_id(1,"endturn",id_room)


func press_endturn():
	time_count = -100

func _on_timer_timeout() -> void:
	var timer = get_node("/root/main/scene_holder/game/time_set/tbg/timer")
	timer.text = str(time_count)
	if time_count > 0:
		time_count -= 1
	else:
		$Timer.stop()

func open_and_close(card_button):
	
	var c_name = card_button.get_meta("card_name",card_button)
	var what_the_close
	if c_name == "plus":
		what_the_close = get_node("/root/main/scene_holder/game/cal")
		if what_the_close.visible == false:
			cal_card()
		var land = get_node("/root/main/scene_holder/game/land")
		if land != null:
			if land.visible == true:
				land.visible = false
		what_the_close.visible = !what_the_close.visible
	elif c_name == "hum":
		what_the_close = get_node("/root/main/scene_holder/game/cal")
		var land = get_node("/root/main/scene_holder/game/land")
		if what_the_close.visible == true:
			what_the_close.visible = false
		land.visible = !land.visible
	elif c_name == "asset_gold" || c_name == "science_gold" || c_name == "gold":
		what_the_close = get_node("/root/main/scene_holder/game/golden")
		what_the_close.visible = !what_the_close.visible

func _on_leave_pressed() -> void:
	$leave_panel.visible = true
	$leave.visible = false


func _on_gui_input(event: InputEvent, card_button) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			
			c_ppp = card_button
			$Timer_tap.start()
	elif event is InputEventScreenTouch  and not event.pressed:
		$Timer_tap.stop()
		focus = false
		print("focus:1",focus)
		_on_player_not_hover(card_button)
	




func _on_timer_tap_timeout() -> void:
	focus = true
	_on_player_hover(c_ppp)
	var box = get_node("/root/main/scene_holder/game/box")
	if box != null:
		for child in box.get_children():
			child.visible = true
	$Timer_tap.stop()


func _on_touch_screen_button_released() -> void:
	print("focus:12",focus)
	$Timer_tap.stop()
	focus = false
	
	var my_log_panel = get_node("/root/main/scene_holder/game/log")
	if my_log_panel != null:
		for child in my_log_panel.get_children():
				child.queue_free()
	if c_ppp != null:
		_on_player_hover_not_scale(c_ppp)
		c_ppp = null


func _on_touch_screen_button_pressed() -> void:
	print("phone_pressed")
