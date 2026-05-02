class_name Bresenham
static func line(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
		var points : Array[Vector2i] = []
		var current := from
		var dx := absi(to.x - current.x)
		var dy := -absi(to.y - current.y)
		var sx := 1 if current.x < to.x else -1
		var sy := 1 if current.y < to.y else -1
		var err := dx + dy
		
		while true:
			points.append(current)
			if current == to:
				break
			var e2 := 2 * err
			if e2 >= dy:
				err += dy
				current.x += sx
			if e2 <= dx:
				err += dx
				current.y += sy
		return points
