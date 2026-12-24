extends CanvasLayer

@onready var countdown_label: Label = $Control/CountdownLabel
@onready var message_label: Label = $Control/MessageLabel
var countdown_tween: Tween

func _ready() -> void:
	hide()

func update_countdown(seconds: int) -> void:
	show()
	
	if countdown_tween and countdown_tween.is_running():
		countdown_tween.kill()
	
	if seconds < 0:
		countdown_label.hide()
		message_label.text = "Ready or not... Here I come!"
		message_label.modulate = Color("#DC4141")
		
		countdown_tween = create_tween()
		countdown_tween.tween_interval(2.0)
		countdown_tween.tween_property(message_label, "modulate:a", 0.0, 0.5)
		countdown_tween.tween_callback(hide)
		return
	
	countdown_label.show()
	countdown_label.text = str(seconds)
	message_label.text = "You have ten seconds to hide."
	message_label.modulate = Color("#DDD4C1")
	
	if seconds <= 3:
		countdown_label.modulate = Color("#E44E4E")
	else:
		countdown_label.modulate = Color("#F4EAD4")
	
	countdown_label.pivot_offset = countdown_label.size / 2
	countdown_label.scale = Vector2(1.3, 1.3)
	
	countdown_tween = create_tween()
	countdown_tween.tween_property(
		countdown_label,
		"scale",
		Vector2.ONE,
		0.4
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
