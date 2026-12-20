extends Node2D

@export var dialogue_resource: DialogueResource
@export var custom_ballon: PackedScene
@onready var player = $Player
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	player.enter_dialogue()
	
	animation_player.play("awakening")
	await animation_player.animation_finished
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_ballon,
		dialogue_resource,
		"awakening"
	)
	
	await DialogueManager.dialogue_ended
	
	player.exit_dialogue()
