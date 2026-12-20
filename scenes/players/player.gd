extends CharacterBody2D

enum State {
	NORMAL,
	PUZZLE,
	CAUGHT,
	DIALOGUE
}

var current_state: State = State.NORMAL
@export var speed: float = 150.0
@onready var interaction_area: Area2D = $InteractionArea
var nearby_interactables: Array[Interactable] = []
var current_interactable: Interactable = null
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var facing_direction = "down"


func _physics_process(_delta: float) -> void:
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
			update_animation(direction)
			update_interactable()
		
		State.PUZZLE:
			velocity = Vector2.ZERO
			
			update_animation(Vector2.ZERO)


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
	if current_state == State.DIALOGUE:
		return
	
	if current_state == State.CAUGHT:
		return
	
	if current_state != State.NORMAL:
		return
	
	if event.is_action_pressed("interact"):
		if is_instance_valid(current_interactable):
			current_interactable.interact()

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
