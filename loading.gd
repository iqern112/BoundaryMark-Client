extends TextureRect
var time_count
var tip = ["นี่คือ tipppppp!!!","รู้ไหมบางทีก็ไม่อยากบอกน่ะ ว่าต้องทำไรบ้างอ่ะ","ถ้าไม่เข้าใจว่าเล่นไง ก็หัดอ่านหน้าสอนหน้าเกมดิ","ไม่บอก"] 
var loading = ["r1","r2","r3"]
var loading2 = ["r1","r2","r3"]
var tip_d
var loading_d
var count
var s2
var mode
func _ready():
	$bar/progate.size.x = 0
	
	
	
func stat():
	#mode = randi_range(0,1)
	mode = 1
	if mode == 0:
		loading_d = loading.duplicate()
		var index1 = randi_range(0, loading_d.size() - 1)
		var tex = "res://asset/loading/"+loading_d[index1]+".jpg"
		$"../Secen1".texture = load(tex)
		loading_d.remove_at(index1)
		index1 = randi_range(0, loading_d.size() - 1)
		
		tex = "res://asset/loading/"+loading_d[index1] +".jpg"
		$"../Secen2".texture = load(tex)
		loading_d.remove_at(index1)
		count = 1
		$bar/progate.size.x = 0
		$"..".visible = true
		$AnimationPlayer.play("loop")
		$AudioStreamPlayer2D.stream = load("res://asset/loading/main_load.mp3")
		$AudioStreamPlayer2D.playing = true
		$AudioStreamPlayer2D.autoplay = true
		tip_d = tip.duplicate()
		var index = randi_range(0, tip_d.size() - 1)
		$Control.visible = true
		$Control/emo.text = tip_d[index]
		tip_d.remove_at(index)
		time_count = 5
		$Timer.start()
	elif mode == 1:
		loading_d = loading2.duplicate()
		var index1 = randi_range(0, loading_d.size() - 1)
		var tex = "res://asset/loading/"+loading_d[index1]+".jpg"
		$"../Secen1".texture = load(tex)
		loading_d.remove_at(index1)
		index1 = randi_range(0, loading_d.size() - 1)
		
		tex = "res://asset/loading/"+loading_d[index1] +".jpg"
		$"../Secen2".texture = load(tex)
		loading_d.remove_at(index1)
		count = 1
		$bar/progate.size.x = 0
		$"..".visible = true
		$AnimationPlayer.play("loop")
		$AudioStreamPlayer2D.stream = load("res://asset/loading/main_load.mp3")
		$AudioStreamPlayer2D.playing = true
		$AudioStreamPlayer2D.autoplay = true
		tip_d = tip.duplicate()
		var index = randi_range(0, tip_d.size() - 1)
		$Control.visible = false
		$Control/emo.text = tip_d[index]
		tip_d.remove_at(index)
		time_count = 5
		$Timer.start()
	
func stop():
	$"..".visible = false
	$AnimationPlayer.stop()
	var audio_back = get_node("/root/main/scene_holder/game/AudiobackG")
	if mode == 0:
		$AudioStreamPlayer2D.stream = load("res://asset/loading/open_game.mp3")
		audio_back.stream = load("res://asset/loading/back.mp3")
	elif mode == 1:
		$AudioStreamPlayer2D.stream = load("res://asset/loading/open_game.mp3")
		audio_back.stream = load("res://asset/loading/back.mp3")
	$AudioStreamPlayer2D.playing = true
	$AudioStreamPlayer2D.autoplay = false
	audio_back.playing = true
	time_count = 5
	$Timer.stop()

func finit():
	$bar/progate.size.x = $bar/progate.size.x + 275

func _on_timer_timeout() -> void:
	if time_count > 0:
		time_count -= 1
		
	else:
		if tip_d.size() == 0:
			tip_d = tip.duplicate()
		var index = randi_range(0, tip_d.size() - 1)
		$Control/emo.text = tip_d[index]
		tip_d.remove_at(index)
		time_count = 5
func chan():
	if mode == 0:
		if loading_d == null:
			loading_d = loading.duplicate()
		if loading_d.size() == 0:
			loading_d = loading.duplicate()
			loading_d.erase(s2)
	elif mode == 1:
		if loading_d == null:
			loading_d = loading2.duplicate()
		if loading_d.size() == 0:
			loading_d = loading2.duplicate()
			loading_d.erase(s2)
			
	var index1 = randi_range(0, loading_d.size() - 1)
	var tex
	if mode == 0:
		tex = "res://asset/loading/"+loading_d[index1]+".jpg"
	elif mode == 1:
		tex = "res://asset/loading/"+loading_d[index1]+".jpg"
	if count == 1:
		$"../Secen1".texture = load(tex)
		count = 0
	else:
		$"../Secen2".texture = load(tex)
		count = 1
	
	s2 = loading_d[index1]
	loading_d.remove_at(index1)
