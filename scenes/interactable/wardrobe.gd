extends Interactable
class_name Wardrobe

func _ready() -> void:
	super._ready()
	print("wardrobe ready")

func interact() -> void:
	
	var player = get_tree().get_first_node_in_group("player")
	
	if is_instance_valid(player):
		player.enter_hiding(self)
