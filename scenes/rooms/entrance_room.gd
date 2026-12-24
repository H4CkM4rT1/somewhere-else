extends Node2D

@export var dialogue_resource: DialogueResource
@export var custom_ballon: PackedScene
@onready var player = $Player
@onready var door = $Door
@onready var aion = $AionNPC
var introduction_finished: bool = false
var is_talking: bool = false

func _ready() -> void:
	aion.interaction_requested.connect(_on_aion_interacted)

func _on_aion_interacted() -> void:
	if is_talking:
		return
	
	if not introduction_finished:
		await play_dialogue("introduction")
		introduction_finished = true
		door.unlock()
	else:
		await play_dialogue("already_explained")

func play_dialogue(title: String) -> void:
	is_talking = true
	player.enter_dialogue()
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_ballon,
		dialogue_resource,
		title,
		[self]
	)
	
	await DialogueManager.dialogue_ended
	
	player.exit_dialogue()
	is_talking = false
