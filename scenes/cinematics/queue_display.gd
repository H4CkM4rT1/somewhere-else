extends Node2D

@onready var number: Label = $Background/Screen/Number
var current_number: int = 0

func _ready() -> void:
	update_display()

func _on_timer_timeout() -> void:
	current_number += 1
	
	if current_number >= 10:
		current_number = 0
	
	update_display()

func update_display() -> void:
	number.text = "%07d" % current_number
