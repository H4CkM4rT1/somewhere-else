extends Interactable
class_name Door

@export var is_locked: bool = true
@export var next_room: PackedScene

func interact() -> void:
	if is_locked or SceneTransition.is_transitioning:
		return
	
	
	var player = get_tree().get_first_node_in_group("player")
	
	if is_instance_valid(player):
		player.enter_dialogue()
	
	SceneTransition.change_room(next_room)

func unlock() -> void:
	is_locked = false
