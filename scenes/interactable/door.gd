extends Interactable
class_name Door

@export var is_locked: bool = true
@export var next_room: PackedScene
@onready var locked_sfx: AudioStreamPlayer2D = $LockedSFX
@onready var open_sfx: AudioStreamPlayer2D = $OpenSFX
var is_opening: bool = false

func interact() -> void:
	if is_opening or SceneTransition.is_transitioning:
		return
	
	if is_locked:
		locked_sfx.play()
		return
	
	is_opening = true
	
	var player = get_tree().get_first_node_in_group("player")
	
	if is_instance_valid(player):
		player.enter_dialogue()
	
	open_sfx.play()
	
	if open_sfx.stream != null:
		await open_sfx.finished
	
	SceneTransition.change_room(next_room)

func unlock() -> void:
	is_locked = false
