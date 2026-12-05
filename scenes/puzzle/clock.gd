extends Interactable
class_name Clock
signal hour_changed

@export_range(1, 12) var current_hour: int = 12
@export var clock_ui: CanvasLayer

func interact() -> void:
	if is_instance_valid(clock_ui):
		clock_ui.open_clock(self)

func change_hour(amount: int) -> void:
	current_hour += amount
	
	if current_hour > 12:
		current_hour = 1
	
	if current_hour < 1:
		current_hour = 12
	
	hour_changed.emit()
