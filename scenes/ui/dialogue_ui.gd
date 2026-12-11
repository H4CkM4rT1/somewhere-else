extends CanvasLayer
class_name DialogueUI

signal dialogue_finished

@onready var interface: Control = $Interface
@onready var dialogue_box: Panel = $Interface/DialogueBox
@onready var portrait: TextureRect = $Interface/DialogueBox/Portrait
@onready var speaker_name: Label = $Interface/DialogueBox/SpeakerName
@onready var dialogue_text: RichTextLabel = $Interface/DialogueBox/DialogueText
@onready var continue_hint: Label = $Interface/DialogueBox/ContinueHint
@onready var typewriter_timer: Timer = $TypewriterTimer
var dialogue_lines: Array[Dictionary] = []
var current_lines: int = 0
var is_active: bool = false
var is_typing: bool = false

func  _ready() -> void:
	interface.hide()
	typewriter_timer.stop()
