extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var black_screen: ColorRect = $BlackScreen
var is_transitioning: bool = false

func _ready() -> void:
	black_screen.modulate.a = 0.0

func change_room(next_room: PackedScene) -> void:
	if is_transitioning or next_room == null:
		return
	
	is_transitioning = true
	
	animation_player.play("fade_out")
	await  animation_player.animation_finished
	
	var error = get_tree().change_scene_to_packed(next_room)
	
	if error == OK:
		await get_tree().scene_changed
	
	animation_player.play("fade_in")
	await  animation_player.animation_finished
	
	is_transitioning = false
