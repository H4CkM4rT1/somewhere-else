extends CharacterBody2D
class_name AionGuide

enum State {
	IDLE,
	WALKING,
	WAITING,
	TALKING,
	FINISHED
}

var state: State = State.IDLE
@export var speed: float = 85.0
@export var wait_distance: float = 130.0
@export var resume_distance: float = 80.0
@export var player: CharacterBody2D
@export var waypoints: Array[Marker2D] = []
@export var dialogue_waypoints: Array[int] = [0, 1, 2, 3, 4]
var current_waypoint: int = 0
var waiting_for_dialogue: bool = false

signal route_finished
signal waypoint_reached(index: int)

func start_route() -> void:
	if waypoints.is_empty():
		return
	
	current_waypoint = 0
	state = State.WALKING

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	
	match state:
		State.WALKING:
			process_walking()
		State.WAITING:
			process_waiting()
		_:
			velocity = Vector2.ZERO

func process_walking() -> void:
	var target = waypoints[current_waypoint].global_position
	
	if global_position.distance_to(target) < 5.0:
		velocity = Vector2.ZERO
		
		if current_waypoint in dialogue_waypoints:
			waiting_for_dialogue = true
			state = State.WAITING
		else:
			advance_waypoint()
		
		return
	
	var distance_to_player: float = global_position.distance_to(player.global_position)
	
	if distance_to_player > wait_distance and is_player_behind():
		state = State.WAITING
		velocity = Vector2.ZERO
		return
	
	var direction = global_position.direction_to(target)
	
	velocity = direction * speed
	move_and_slide()

func advance_waypoint() -> void:
	current_waypoint += 1
	
	if current_waypoint >= waypoints.size():
		state = State.FINISHED
		velocity = Vector2.ZERO
		route_finished.emit()

func process_waiting() -> void:
	velocity = Vector2.ZERO
	
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if waiting_for_dialogue:
		if distance_to_player <= resume_distance:
			state = State.TALKING
			waiting_for_dialogue = false
			waypoint_reached.emit(current_waypoint)
		
		return
	
	if distance_to_player <= resume_distance or not is_player_behind():
		state = State.WALKING

func is_player_behind() -> bool:
	var target = waypoints[current_waypoint].global_position
	
	var forward = global_position.direction_to(target)
	
	var direction_to_player = global_position.direction_to(player.global_position)
	
	return forward.dot(direction_to_player) < 0.0
	

func resume_route() -> void:
	if state != State.TALKING:
		return
	
	state = State.WALKING
	advance_waypoint() 
