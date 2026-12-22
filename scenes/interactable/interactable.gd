extends Area2D
class_name Interactable

@onready var label: CanvasItem = $Label

func _ready() -> void:
	label.hide()

func show_prompt() -> void:
	label.show()

func hide_prompt() -> void:
	label.hide()

func interact() -> void:
	print("interaccion realizada")
