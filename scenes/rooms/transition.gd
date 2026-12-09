extends CanvasLayer
class_name RoomTransition

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var reset_sound: AudioStreamPlayer = $ResetSound
var is_trainsitioning: bool = false

func restart_room() -> void:
	if is_trainsitioning:
		return
	is_trainsitioning = true
	
	if reset_sound.stream != null:
		reset_sound.play()
	
	animation_player.play("fade_out")
	
	await animation_player.animation_finished
	
	get_tree().reload_current_scene()
