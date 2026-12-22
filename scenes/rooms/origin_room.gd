extends Node2D

@export var dialogue_resource: DialogueResource
@export var custom_ballon: PackedScene
@onready var player = $Player
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var interruption_distances: Array[float] = [
	40.0,
	60.0,
	80.0,
	50.0
]
@export var interruption_titles: Array[String] = [
	"interruption_1",
	"interruption_2",
	"interruption_3",
	"interruption_4"
	
]
var distance_walked: float = 0.0
var last_position: Vector2
var interruption_count: int = 0
var tracking_movement: bool = false
@onready var door = $Door

func _ready() -> void:
	player.enter_dialogue()
	
	animation_player.play("awakening")
	await animation_player.animation_finished
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_ballon,
		dialogue_resource,
		"awakening"
	)
	
	await DialogueManager.dialogue_ended
	
	player.exit_dialogue()
	start_tracking()

func _physics_process(_delta: float) -> void:
	if not tracking_movement:
		return
	
	if interruption_count >= interruption_distances.size():
		return
	
	var current_position = player.global_position
	
	distance_walked += last_position.distance_to(current_position)
	
	last_position = current_position
	
	if distance_walked >= interruption_distances[interruption_count]:
			start_interruption(interruption_titles[interruption_count])


func start_tracking() -> void:
	distance_walked = 0.0
	last_position = player.global_position
	tracking_movement = true

func start_interruption(dialogue_title: String) -> void:
	tracking_movement = false
	player.enter_dialogue()
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_ballon,
		dialogue_resource,
		dialogue_title
	)
	
	await DialogueManager.dialogue_ended
	
	interruption_count += 1
	player.exit_dialogue()
	
	if interruption_count < interruption_distances.size():
		start_tracking()
	else:
		door.unlock()
		print("The narrator is finally gone")
