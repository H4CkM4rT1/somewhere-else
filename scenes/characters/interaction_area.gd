extends Interactable

@onready var aion: Aion = get_parent()

func interact() -> void:
	aion.start_game()
