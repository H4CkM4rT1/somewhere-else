extends Control

@export var intro_scene: PackedScene
@onready var play_button: Button = $MenuButtons/StartButton
@onready var exit_button: Button = $MenuButtons/ExitButton

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	
func _on_play_pressed() -> void:
	if SceneTransition.is_transitioning:
		return
		
	if intro_scene == null:
		return
		
	play_button.disabled = true
	exit_button.disabled = true
		
	SceneTransition.change_room(intro_scene)

func _on_exit_pressed() -> void:
	if SceneTransition.is_transitioning:
		return
	
	get_tree().quit()
