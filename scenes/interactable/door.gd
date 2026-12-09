extends Interactable
class_name Door

@export var is_locked: bool = true
@export var next_room: PackedScene

func interact() -> void:
	if is_locked:
		print("la puerta es cerrada")
		return
		
	if next_room != null:
		get_tree().change_scene_to_packed(next_room)
	else:
		print("entrando a la siguiente habitacion")

func unlock() -> void:
	is_locked = false
	print("La puerta se ha desbloqueado")
