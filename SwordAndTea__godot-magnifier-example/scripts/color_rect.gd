extends TextureRect

func _ready():
	pass

func _input(event):
	if event is InputEventMouseMotion:
		print("mouse motion")
		position = get_viewport().get_mouse_position()
	
