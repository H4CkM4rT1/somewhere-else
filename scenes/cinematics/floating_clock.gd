extends Node2D

@export var float_height: float = 12.0
@export var float_speed: float = 1.5
@export var rotation_amount: float = 10.0
@onready var sprite: Sprite2D = $Sprite2D
var time: float = 0.0
var initial_position: Vector2
var initial_rotation: float

func _ready() -> void:
	initial_position = sprite.position
	initial_rotation = sprite.rotation
	time = randf_range(0.0, TAU)
	

func _process(delta: float) -> void:
	time += delta * float_speed
	
	sprite.position.y = initial_position.y \
		+ sin(time) * float_height
	
	sprite.rotation = initial_rotation \
		+ sin(time) * deg_to_rad(rotation_amount)
