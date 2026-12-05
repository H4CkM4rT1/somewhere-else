extends Node

signal puzzle_solved

@export var clock_1: Clock
@export var clock_2: Clock
@export var clock_3: Clock
var is_solved: bool = false

func _ready() -> void:
	clock_1.hour_changed.connect(check_solution)
	clock_2.hour_changed.connect(check_solution)
	clock_3.hour_changed.connect(check_solution)
	
	check_solution()

func check_solution() -> void:
	if is_solved:
		return
	
	if clock_1.current_hour == 3 and clock_2.current_hour == 6 and clock_3.current_hour == 9:
		
		is_solved = true
		print("Puzzle resuelto")
		puzzle_solved.emit()
