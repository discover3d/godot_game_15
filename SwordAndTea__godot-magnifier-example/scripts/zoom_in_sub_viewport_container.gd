extends SubViewportContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mouse_postion := get_viewport().get_mouse_position()
		position = mouse_postion - size / 2
		$SubViewport/Camera2D.position = position + size/2
