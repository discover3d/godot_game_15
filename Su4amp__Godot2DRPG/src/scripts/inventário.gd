extends Control



func _ready() -> void:
	$".".visible = false

var toggle = false;

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Escape") && toggle == false:
		$".".visible = true
		toggle = true
	elif Input.is_action_just_pressed("Escape") && toggle == true:
		$".".visible = false
		toggle = false
