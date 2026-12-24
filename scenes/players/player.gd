extends CharacterBody2D

enum State {
	NORMAL,
	PUZZLE,
	CAUGHT,
	DIALOGUE,
	HIDING
}

var current_state: State = State.NORMAL
@export var speed: float = 150.0
@onready var interaction_area: Area2D = $InteractionArea
var nearby_interactables: Array[Interactable] = []
var current_interactable: Interactable = null
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var facing_direction = "down"
var current_wardrobe: Wardrobe = null
@export var amibition_light: PointLight2D
var original_light_energy: float = 1.0
@export_group("Footsteps")
@export var footsteps_enabled: bool = false
@export var footsteps_interval: float = 0.32
@onready var footsteps: AudioStreamPlayer2D = $Footsteps
var footstep_timer: float = 0.0

func _ready() -> void:
	if is_instance_valid(amibition_light):
		original_light_energy = amibition_light.energy


func _physics_process(delta: float) -> void:
	if current_state == State.DIALOGUE:
		velocity = Vector2.ZERO
		update_animation(Vector2.ZERO)
		return
	
	if current_state == State.CAUGHT:
		velocity = Vector2.ZERO
		return
	
	match  current_state:
		State.NORMAL:
			var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
			velocity = direction * speed
	
			move_and_slide()
			update_footsteps(delta)
			update_animation(direction)
			update_interactable()
		
		State.PUZZLE:
			velocity = Vector2.ZERO
			
			update_animation(Vector2.ZERO)
		
		State.HIDING:
			velocity = Vector2.ZERO


func _on_interaction_area_area_entered(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactables.append(area)


func _on_interaction_area_area_exited(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactables.erase(area)

func update_interactable() -> void:
	var closest: Interactable = null
	var min_distance: float = INF
	
	for object in nearby_interactables:
		if not is_instance_valid(object):
			continue
	
		var distance = global_position.distance_to(object.global_position)
	
		if distance < min_distance:
			min_distance = distance
			closest = object
	
	if current_interactable != closest:
		if is_instance_valid(current_interactable):
			current_interactable.hide_prompt()
		current_interactable = closest
		
		if is_instance_valid(current_interactable):
			current_interactable.show_prompt()

func _unhandled_input(event: InputEvent) -> void:
	if current_state == State.HIDING:
		if event.is_action_pressed("interact"):
			exit_hiding()
			get_viewport().set_input_as_handled()
		return
	
	if current_state != State.NORMAL:
		return
	
	if event.is_action_pressed("interact"):
		if is_instance_valid(current_interactable):
			current_interactable.interact()
			get_viewport().set_input_as_handled()

func enter_puzzle() -> void:
	if current_state == State.CAUGHT:
		return
	
	current_state = State.PUZZLE
	velocity = Vector2.ZERO

func exit_puzzle() -> void:
	if current_state == State.CAUGHT:
		return
	
	current_state = State.NORMAL

func get_caught() -> void:
	current_state = State.CAUGHT
	velocity = Vector2.ZERO

func update_animation(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
	
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				facing_direction = "right"
			else:
				facing_direction = "left"
		
		else:
			if direction.y > 0:
				facing_direction = "down"
			else:
				facing_direction = "up"
		
		animated_sprite.play("walk_" + facing_direction)
	
	else:
		animated_sprite.play("idle_" + facing_direction)

func enter_dialogue() -> void:
	current_state = State.DIALOGUE
	velocity = Vector2.ZERO
	update_animation(Vector2.ZERO)

func exit_dialogue() -> void:
	current_state = State.NORMAL

func enter_hiding(wardrobe: Wardrobe) -> void:
	
	if current_state != State.NORMAL:
		return
	
	current_wardrobe = wardrobe
	current_state = State.HIDING
	velocity = Vector2.ZERO
	
	update_animation(Vector2.ZERO)
	animated_sprite.hide()
	
	if is_instance_valid(amibition_light):
		amibition_light.energy = original_light_energy * 0.15
	
	current_wardrobe.show_prompt()

func exit_hiding() -> void:
	if current_state != State.HIDING:
		return
	
	current_state = State.NORMAL
	animated_sprite.show()
	
	if is_instance_valid(amibition_light):
		amibition_light.energy = original_light_energy
	
	current_wardrobe = null
	
	update_animation(Vector2.ZERO)
	update_interactable()

func is_hiding() -> bool:
	return current_state == State.HIDING

func update_footsteps(delta: float) -> void:
	if not footsteps_enabled:
		return
	
	if current_state != State.NORMAL:
		footstep_timer = 0.0
		return
	
	if get_real_velocity().length() < 5.0:
		footstep_timer = 0.0
		return
	
	footstep_timer -= delta
	
	if footstep_timer <= 0.0:
		footsteps.pitch_scale = randf_range(0.90, 1.10)
		footsteps.play()
		footstep_timer = footsteps_interval
