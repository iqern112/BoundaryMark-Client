extends TextureRect
var time_count
var tip = ["นี่คือ tipppppp!!!","รู้ไหมบางทีก็ไม่อยากบอกน่ะ ว่าต้องทำไรบ้างอ่ะ","ถ้าไม่เข้าใจว่าเล่นไง ก็หัดอ่านหน้าสอนหน้าเกมดิ","ไม่บอก"] 
var loading = ["259832961_446459417048022_5828349894283915047_n","260235001_451131789899071_2091789445465700087_n","273018356_1327591414333954_6763042465151922051_n","274708813_151312990668165_452445016353398255_n","328505875_500931245529335_1372329949859550027_n","330018158_3008149039489202_2661015699872808243_n"]
var tip_d
var loading_d
var count
var s2
func _ready():
	$bar/progate.size.x = 0
	
	
	
func stat():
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
	$AudioStreamPlayer2D.stream = load("res://asset/loading/Wii Shop Channel Main Theme (HQ).mp3")
	$AudioStreamPlayer2D.playing = true
	$AudioStreamPlayer2D.autoplay = true
	tip_d = tip.duplicate()
	var index = randi_range(0, tip_d.size() - 1)
	$Control/emo.text = tip_d[index]
	tip_d.remove_at(index)
	time_count = 5
	$Timer.start()
	
func stop():
	$"..".visible = false
	$AnimationPlayer.stop()
	$AudioStreamPlayer2D.stream = load("res://asset/loading/Rezero Respawn Sound Effect (Clean Perfect).mp3")
	$AudioStreamPlayer2D.playing = true
	$AudioStreamPlayer2D.autoplay = false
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
	if loading_d == null:
		loading_d = loading.duplicate()
	if loading_d.size() == 0:
		loading_d = loading.duplicate()
		loading_d.erase(s2)
	var index1 = randi_range(0, loading_d.size() - 1)
	var tex = "res://asset/loading/"+loading_d[index1]+".jpg"
	if count == 1:
		$"../Secen1".texture = load(tex)
		count = 0
	else:
		$"../Secen2".texture = load(tex)
		count = 1
	
	s2 = loading_d[index1]
	loading_d.remove_at(index1)
	
	
		
