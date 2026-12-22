extends Node2D

enum State {
	BEFORE_ENCOUNTER,
	INTRODUCTION,
	WAITING_FOR_TURN,
	SECOND_CONVERSATION,
	COMPLETED
}

var state: State = State.BEFORE_ENCOUNTER
var is_talking: bool = false
@export var dialogue_resource: DialogueResource
@export var custom_balloon: PackedScene
@onready var player = $Player
@onready var door = $Door
@onready var aion = $AionNPC
@onready var camera: Camera2D = $Player/Camera2D2
@onready var counter_focus: Marker2D = $CounterFocus
var original_camera_position: Vector2
var original_camera_zoom: Vector2
var original_smoothing: bool

func _ready() -> void:
	aion.interaction_requested.connect(_on_aion_interacted)
	
	for chair in get_tree().get_nodes_in_group("waiting_chairs"):
		chair.interaction_requested.connect(_on_chair_interacted)

func _on_aion_interacted() -> void:
	if is_talking:
		return
	
	match state:
		State.INTRODUCTION:
			await play_dialogue("aion_intro")
			state = State.WAITING_FOR_TURN
			set_chairs_enabled(true)
		State.SECOND_CONVERSATION:
			await play_dialogue("aion_final")
			state = State.COMPLETED
			door.unlock()

func _on_chair_interacted() -> void:
	if is_talking:
		return
	
	if state != State.WAITING_FOR_TURN:
		return
	
	set_chairs_enabled(false)
	
	await play_dialogue("waiting_for_turn")
	
	state = State.SECOND_CONVERSATION

func play_dialogue(title: String) -> void:
	is_talking = true
	player.enter_dialogue()
	
	DialogueManager.show_dialogue_balloon_scene(
		custom_balloon,
		dialogue_resource,
		title,
		[self]
	)
	
	await DialogueManager.dialogue_ended
	
	player.exit_dialogue()
	is_talking = false

func set_chairs_enabled(enabled: bool) -> void:
	for chair in get_tree().get_nodes_in_group("waiting_chairs"):
		chair.interaction_enabled = enabled
		
		if not enabled:
			chair.hide_prompt()


func _on_encounter_trigger_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	
	if state != State.BEFORE_ENCOUNTER or is_talking:
		return
	
	$EncounterTrigger.set_deferred("monitoring", false)
	
	await play_dialogue("aion_encounter")
	
	state = State.INTRODUCTION

func focus_counter() -> void:
	original_camera_position = camera.position
	original_camera_zoom = camera.zoom
	original_smoothing = camera.position_smoothing_enabled
	
	camera.position_smoothing_enabled = false
	
	var tween = create_tween()
	
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property(
		camera,
		"global_position",
		counter_focus.global_position,
		1.5
	)
	
	tween.tween_property(
		camera,
		"zoom",
		Vector2(4.0, 4.0),
		1.5
	)
	
	await tween.finished

func return_camera() -> void:
	var tween = create_tween()
	
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property(
		camera,
		"position",
		original_camera_position,
		1.5
	)
	
	tween.tween_property(
		camera,
		"zoom",
		original_camera_zoom,
		1.5
	)
	
	await tween.finished
	
	camera.position_smoothing_enabled = original_smoothing
