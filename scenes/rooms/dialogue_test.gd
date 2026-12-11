extends Node2D

@export var dialogue_resource: DialogueResource
@export var custom_balloon: PackedScene

func _ready() -> void:
	DialogueManager.show_dialogue_balloon_scene(
		custom_balloon,
		dialogue_resource,
		"awakening"
	)
