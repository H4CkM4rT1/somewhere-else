extends Interactable

signal interaction_requested

var interaction_enabled: bool = false

func interact() -> void:
	if not interaction_enabled:
		return
	
	interaction_requested.emit()

func show_prompt() -> void:
	if interaction_enabled:
		super.show_prompt()
	else:
		hide_prompt()
