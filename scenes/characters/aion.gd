extends CharacterBody2D
class_name Aion

enum State {
	IDLE,
	COUNTDOWN,
	SEARCH,
	CHASE,
	INVESTIGATE,
	CAUGHT,
	FINISHED
}

@export var speed: float = 100.0
@export var countdown_time: int = 10
var  current_state: State = State.IDLE
var remaining_time: int = 0
@onready var countdown_timer: Timer = $CountdownTimer
@onready var countdown_label: Label = $CountdownLabel
@export var patrol_points: Array[Marker2D] = []
var current_patrol_index: int = 0
var patrol_direction: int = 1
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
var detected_player: CharacterBody2D = null
@onready var vision_ray: RayCast2D = $VisionRay
@export var chase_speed: float = 130.0
@export var investigation_duration: float = 3.0
var last_know_position: Vector2
var investigation_timer: float = 0.0
@onready var catch_area: Area2D = $CatchArea
@export var room_transition: RoomTransition
@onready var aura_light: PointLight2D = $AuraLight

signal countdown_changed(seconds: int)

func start_game() -> void:
	if current_state != State.IDLE:
		return
	
	current_state = State.COUNTDOWN
	remaining_time = countdown_time
	
	countdown_label.hide()
	countdown_changed.emit(remaining_time)
	
	countdown_timer.start()

func finish_game() -> void:
	current_state = State.FINISHED
	countdown_timer.stop()
	countdown_label.hide()
	velocity = Vector2.ZERO

func _on_countdown_timer_timeout() -> void:
	remaining_time -= 1
	
	countdown_changed.emit(remaining_time)
	
	if remaining_time < 0:
		countdown_timer.stop()
		countdown_label.hide()
		current_state = State.SEARCH
		set_patrol_target()

func set_patrol_target() -> void:
	if patrol_points.is_empty():
		return
	
	navigation_agent.target_position = patrol_points[current_patrol_index].global_position

func advance_patrol() -> void:
	if patrol_points.size() <= 1:
		return
	
	if current_patrol_index == patrol_points.size() - 1:
		patrol_direction = -1
	
	elif current_patrol_index == 0:
		patrol_direction = 1
	
	current_patrol_index += patrol_direction
	
	set_patrol_target()

func process_search() -> void:
	if can_see_player():
		start_chase()
		return
	else:
		countdown_label.hide()
	
	if patrol_points.is_empty():
		velocity = Vector2.ZERO
		return
	
	if navigation_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		advance_patrol()
		return
	
	move_to_target(speed)

func process_chase() -> void:
	if not can_see_player():
		start_investigation()
		return
	
	if catch_area.overlaps_body(detected_player):
		catch_player()
		return
	
	last_know_position = detected_player.global_position
	navigation_agent.target_position = last_know_position
	
	move_to_target(chase_speed)

func process_investigation(delta: float) -> void:
	if can_see_player():
		start_chase()
		return
	
	if not navigation_agent.is_navigation_finished():
		move_to_target(speed)
		return
	
	velocity = Vector2.ZERO
	
	investigation_timer -= delta
	
	if investigation_timer <= 0:
		current_state = State.SEARCH
		countdown_label.hide()
		set_patrol_target()
		

func _physics_process(delta: float) -> void:
	match current_state:
		State.IDLE:
			velocity = Vector2.ZERO
		State.COUNTDOWN:
			velocity = Vector2.ZERO
		State.SEARCH:
			process_search()
		State.CHASE:
			process_chase()
		State.INVESTIGATE:
			process_investigation(delta)
		State.CAUGHT:
			velocity = Vector2.ZERO
		State.FINISHED:
			velocity = Vector2.ZERO
	
	update_light()


func _on_detection_area_body_entered(body: Node2D) -> void:
	
	if body.is_in_group("player"):
		detected_player = body as CharacterBody2D


func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == detected_player:
		detected_player = null

func can_see_player() -> bool:
	if not is_instance_valid(detected_player):
		return false
	
	if detected_player.is_hiding():
		return false
	
	vision_ray.target_position = vision_ray.to_local(detected_player.global_position)
	vision_ray.force_raycast_update()
	
	return vision_ray.get_collider() == detected_player

func move_to_target(movement_speed: float) -> void:
	if navigation_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		return
	
	var next_position = navigation_agent.get_next_path_position()
	var direction = global_position.direction_to(next_position)
	
	velocity = direction * movement_speed
	
	move_and_slide()

func start_chase() -> void:
	current_state = State.CHASE
	
	countdown_label.text = "!"
	countdown_label.show()
	
	last_know_position = detected_player.global_position
	navigation_agent.target_position = last_know_position

func start_investigation() -> void:
	current_state = State.INVESTIGATE
	
	countdown_label.text = "?"
	countdown_label.show()
	
	investigation_timer = investigation_duration
	
	navigation_agent.target_position = last_know_position


func _on_catch_area_body_entered(body: Node2D) -> void:
	if current_state != State.CHASE:
		return
	
	if body.is_in_group("player"):
		if body.is_hiding():
			return
		
		catch_player()

func catch_player() -> void:
	if current_state != State.CHASE:
		return
	
	if not is_instance_valid(detected_player):
		return
	
	if detected_player.is_hiding():
		return
	
	current_state = State.CAUGHT
	velocity = Vector2.ZERO
	
	detected_player.get_caught()
	
	countdown_label.text = "Found You"
	countdown_label.show()
	
	room_transition.restart_room()

func update_light() -> void:
	match current_state:
		State.IDLE, State.COUNTDOWN:
			aura_light.color = Color("D63232")
			aura_light.energy = 0.4
		
		State.SEARCH:
			aura_light.color = Color("D63232")
			aura_light.energy = 0.8
		
		State.CHASE:
			aura_light.color = Color("FF2020")
			aura_light.energy = 1.0
		
		State.INVESTIGATE:
			aura_light.color = Color("E69B32")
			aura_light.energy = 2.0
		
		State.FINISHED:
			aura_light.energy = 0.0
