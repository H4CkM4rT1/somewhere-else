extends Polygon2D

@export var radius_x: float = 18.0
@export var radius_y: float = 5.0

func _ready() -> void:
	var points = PackedVector2Array()
	
	for i in range(32):
		var angle = TAU * i / 32.0
		
		points.append(Vector2(
			cos(angle) * radius_x,
			sin(angle) * radius_y
		))
	
	polygon = points
	color = Color(0, 0, 0, 0.25)
