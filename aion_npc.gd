extends Interactable

signal interaction_requested

func interact() -> void:
	interaction_requested.emit()
