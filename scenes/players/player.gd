extends CharacterBody2D

@export var speed: float = 150.0
@onready var interaction_area: Area2D = $InteractionArea
var nearby_interactables: Array[Interactable] = []
var current_interactable: Interactable = null


func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	velocity = direction * speed
	
	move_and_slide()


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
