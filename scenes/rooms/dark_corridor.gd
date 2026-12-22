extends Node2D

@export var dialogue_resource: DialogueResource
@export var custom_balloon: PackedScene
@onready var aion: AionGuide = $AionGuide
@onready var player = $Player
@onready var door: Door = $Door

func _ready() -> void:
	aion.waypoint_reached.connect(_on_waypoint_reached)
	aion.route_finished.connect(_on_route_finished)
	
	aion.start_route()

func _on_waypoint_reached(index: int) -> void:
	var dialogue_title = "corridor_" + str(index + 1)
	
	player.enter_dialogue()
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_balloon,
		dialogue_resource,
		dialogue_title,
		[self]
	)
	
	await DialogueManager.dialogue_ended
	
	player.exit_dialogue()
	aion.resume_route()

func _on_route_finished() -> void:
	door.unlock()
