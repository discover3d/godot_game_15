class_name Scheduler
extends Node

# The current global tick of the game — advances as entities take turns.
# Think of it as a timeline of actions; entities act when current_tick >= their next_tick.
# Pretty much inspired by how Cataclysm Dark Days ahead, but I am not sure how they exactly do it
# Because I don't want to look at all that C++
var current_tick: int = 0

# A queue of entities waiting to act, sorted by their next_tick.
# The scheduler processes this list to determine who goes next.
var action_queue: Array[Entity] = []
var player: Entity

var waiting_for_player: bool = false


func setup(player: Entity) -> void:
	self.player = player

func add_entity(entity: Entity) -> void:
	# Set initial tick for the entity to act
	entity.next_tick = current_tick
	# Add entity to queue
	action_queue.append(entity)
	# Sort the queue by soonest next_tick
	sort_queue()

func sort_queue() -> void:
	# Sorts the action queue so entities act in order of next_tick
	action_queue.sort_custom(func(a: Entity, b: Entity) -> bool:
		return a.next_tick < b.next_tick
	)

func process_tick() -> void:
	# Main scheduling loop: runs until player input is needed or queue is empty
	while not waiting_for_player and not action_queue.is_empty():
		# Get the next entity to act
		var entity: Entity = action_queue.pop_front()
		# Advance time to the entity's scheduled tick
		current_tick = entity.next_tick

		# Regenerate MP if depleted
		if entity.mp <= 0:
			entity.mp += entity.speed

		# If it's the player's turn, pause and wait for input
		if entity == player:
			waiting_for_player = true
			return  
		else:
			# Otherwise, let the entity act automatically
			var cost = entity.take_action()
			entity.mp -= cost
			# Reschedule the entity based on remaining Movement Points
			queue_entity(entity)

func queue_entity(entity: Entity) -> void:
	# If out of Movement Points, schedule for a future tick to regenerate
	if entity.mp <= 0:
		entity.next_tick = current_tick + 1
	else:
		# Otherwise, it can act again this same tick
		entity.next_tick = current_tick
	# Re-add the entity to the queue and sort it
	action_queue.append(entity)
	sort_queue()
