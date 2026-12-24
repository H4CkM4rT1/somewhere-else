extends Node

signal puzzle_solved

@export var clock_1: Clock
@export var clock_2: Clock
@export var clock_3: Clock
@export var exit_door: Door
@export var aion: Aion
var is_solved: bool = false
@export var player: CharacterBody2D
@export var clock_ui: ClockUI
@export var dialogue_resource: DialogueResource
@export var custom_ballon: PackedScene

func _ready() -> void:
	clock_1.hour_changed.connect(check_solution)
	clock_2.hour_changed.connect(check_solution)
	clock_3.hour_changed.connect(check_solution)
	
	puzzle_solved.connect(aion.finish_game)
	puzzle_solved.connect(_on_puzzle_solved)
	
	check_solution()

func check_solution() -> void:
	if is_solved:
		return
	
	if clock_1.current_hour == 3 and clock_2.current_hour == 6 and clock_3.current_hour == 9:
		
		is_solved = true
		puzzle_solved.emit()

func _on_puzzle_solved() -> void:
	await get_tree().process_frame
	
	if clock_ui.visible:
		clock_ui.close_clock()
	
	await get_tree().create_timer(1.0).timeout
	
	await play_dialogue("aion_ending")
	
	exit_door.unlock()

func play_dialogue(tilte: String) -> void:
	
	player.enter_dialogue()
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_ballon,
		dialogue_resource,
		tilte,
		[self]
	)
	
	await DialogueManager.dialogue_ended
	player.exit_dialogue()
