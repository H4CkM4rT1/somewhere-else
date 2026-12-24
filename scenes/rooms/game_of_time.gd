extends Node2D

@onready var aion: Aion = $Aion
@onready var countdown_ui = $CountdownUI

func _ready() -> void:
	aion.countdown_changed.connect(countdown_ui.update_countdown)
	
	await get_tree().process_frame
	
	while SceneTransition.is_transitioning:
		await get_tree().process_frame
	
	aion.start_game()
