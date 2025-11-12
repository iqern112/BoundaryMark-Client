extends PopupPanel

func _ready() -> void:
	var s =get_node("/root/main").scale
	$".".scale = Vector2(s.x,s.y)
