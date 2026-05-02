extends Node2D

@onready var scheduler: Scheduler = $Scheduler

func _ready() -> void:
	var player = Entity.new("Player", 75)
	var actor_b = Entity.new("Joodik", 100)
	var actor_c = Entity.new("Parm", 150)
	
	scheduler.setup(player)
	scheduler.add_entity(player)
	scheduler.add_entity(actor_b)
	scheduler.add_entity(actor_c)

	# Right now we start the game loop heree, because why not.
	scheduler.process_tick()
