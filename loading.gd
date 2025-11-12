extends TextureRect

func stat():
	$".".visible = true
	$AnimationPlayer.play("loop")
	$AudioStreamPlayer2D.stream = load("res://asset/loading/Wii Shop Channel Main Theme (HQ).mp3")
	$AudioStreamPlayer2D.playing = true
	$AudioStreamPlayer2D.autoplay = true
	
func stop():
	$".".visible = false
	$AnimationPlayer.stop()
	$AudioStreamPlayer2D.stream = load("res://asset/loading/Rezero Respawn Sound Effect (Clean Perfect).mp3")
	$AudioStreamPlayer2D.playing = true
	$AudioStreamPlayer2D.autoplay = false
