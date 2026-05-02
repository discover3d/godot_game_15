extends AnimatedSprite2D

var sprite = "Right"

func _process(delta: float) -> void:
	
	if Input.is_action_pressed("Right"):
		sprite = "Right"
		$".".flip_h = false
		$".".animation = "Walking Right"
	elif Input.is_action_pressed("Up"):
		sprite = "Up"
		$".".animation = "Walking Up"
	elif Input.is_action_pressed("Down"):
		sprite = "Down"
		$".".animation = "Walking Down"
	elif Input.is_action_pressed("Left"):
		sprite = "Left"
		$".".flip_h = true
		$".".animation = "Walking Right"
		
		
	if sprite == "Right" && !Input.is_action_pressed("Right"):
		$".".animation = "Idle Right"
	elif sprite == "Up" && !Input.is_action_pressed("Up"):
		$".".animation = "Idle Up"
	elif sprite == "Down" && !Input.is_action_pressed("Down"):
		$".".animation = "Idle Down"
	elif sprite == "Left" && !Input.is_action_pressed("Left"):
		$".".animation = "Idle Right"
		
