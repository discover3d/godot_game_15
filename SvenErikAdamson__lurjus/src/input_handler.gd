class_name InputHandler
extends Node

@onready var scheduler: Scheduler = $"../Scheduler"

func _unhandled_input(event: InputEvent) -> void:
	# Only handle input if it's the player's turn
	if not scheduler.waiting_for_player:
		return

	var player = scheduler.player
	var action = get_action_from_input(event)

	if action:
		# Perform the action for the player
		action.perform(player)
		# Subtract action cost from player's Movement Points
		player.mp -= action.cost
		# Reschedule player entity
		scheduler.queue_entity(player)
		# Resume scheduler loop
		scheduler.waiting_for_player = false
		scheduler.process_tick()

func get_action_from_input(event: InputEvent) -> Action:
	if event.is_action_pressed("ui_up"):
		return MovementAction.new(0, -1)
	elif event.is_action_pressed("ui_down"):
		return MovementAction.new(0, 1)
	elif event.is_action_pressed("ui_left"):
		return MovementAction.new(-1, 0)
	elif event.is_action_pressed("ui_right"):
		return MovementAction.new(1, 0)
	return null
