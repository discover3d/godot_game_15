class_name MovementAction
extends Action

var offset: Vector2i

func _init(dx: int, dy: int) -> void:
	offset = Vector2i(dx, dy)

func perform( entity: Entity) -> void:
	var destination: Vector2i = entity.grid_position + offset
	entity.move(offset)
