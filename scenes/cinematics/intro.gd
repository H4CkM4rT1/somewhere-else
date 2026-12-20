extends Node2D

@export var dialogue_resouce: DialogueResource
@export var custom_ballon: PackedScene
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	DialogueManager.show_dialogue_balloon_scene(
		custom_ballon,
		dialogue_resouce,
		"before_birth"
	)
	
	await DialogueManager.dialogue_ended
	
	animation_player.play("butterfly_flight")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	print("animacion terminanda: ", anim_name)
	if anim_name == "butterfly_flight":
		print("cambiando la escena...")
		get_tree().change_scene_to_file(
			"res://scenes/rooms/origin_room.tscn"
		)
