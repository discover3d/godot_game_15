class_name Entity
extends Node2D 

# Action speed: determines how quickly the entity regenerates MP
var speed: int = 100
# Movement points: used to take actions
var mp: int = 0
# The next tick this entity is scheduled to act
var next_tick: int = 0

var grid_position: Vector2i

func _init(_name: String, _speed: int):
	name = _name
	speed = _speed
	mp = 0
	next_tick = 0

func take_action() -> int:
	print(name, " does something")
	return 100  # Action costs return atm


func move(offset: Vector2i) -> void:
	print(name + " wants to move to " + str(offset))
