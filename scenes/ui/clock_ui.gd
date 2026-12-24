extends CanvasLayer
class_name ClockUI

var active_clock: Clock = null
@onready var hour_label: Label = $Control/Panel/HourLabel
@export var player: CharacterBody2D
@onready var clock_hand: TextureRect = $Control/Panel/ClockFace/ClockHand
@onready var clock_sfx: AudioStreamPlayer = $ClockSFX

func _ready() -> void:
	hide()

func open_clock(clock: Clock) -> void:
	active_clock = clock
	player.enter_puzzle()
	update_display()
	show()

func close_clock() -> void:
	hide()
	active_clock = null
	player.exit_puzzle()

func update_display() -> void:
	if is_instance_valid(active_clock):
		hour_label.text = str(active_clock.current_hour) + ":00"
		clock_hand.rotation_degrees = active_clock.current_hour * 30


func _on_previous_button_pressed() -> void:
	if not is_instance_valid(active_clock):
		return
	
	active_clock.change_hour(-1)
	
	clock_sfx.pitch_scale = randf_range(0.95, 1.05)
	clock_sfx.play()
	
	update_display()


func _on_next_button_pressed() -> void:
	if not is_instance_valid(active_clock):
		return
	
	active_clock.change_hour(1)
	
	clock_sfx.pitch_scale = randf_range(0.95, 1.05)
	clock_sfx.play()
	
	update_display()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("close_puzzle"):
		close_clock()
		get_viewport().set_input_as_handled()


func _on_close_button_pressed() -> void:
	close_clock()
