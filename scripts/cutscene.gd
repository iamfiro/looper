extends Node

signal finished

@export var player: CharacterBody2D
@export var clone_manager: CloneManager
@export var guide: Guide
@export var dialogue: DialogueBox
@export var prompt: KeyPrompt

@export var start_delay: float = 0.8
@export var stop_x: float = 60.0
@export var exit_x: float = 140.0

func _ready() -> void:
	player.can_move = false
	player.can_jump = false
	clone_manager.enabled = false

	_play()

func _play() -> void:
	await get_tree().create_timer(start_delay).timeout

	guide.walk_to(stop_x)
	await guide.arrived

	guide.look_target = player
	dialogue.open(guide)

	await dialogue.say("Hey! You must be new here.")
	await dialogue.say("Let me show you how things work.")

	dialogue.tell("Use A and D to walk. Try both!")
	player.can_move = true
	prompt.open(player, [
		{"key": "A", "caption": "Left", "action": &"move_left"},
		{"key": "D", "caption": "Right", "action": &"move_right"},
	])
	await prompt.completed

	dialogue.tell("Nice! Now press W to jump.")
	player.can_jump = true
	prompt.open(player, [
		{"key": "W", "caption": "Jump", "action": &"jump"},
	])
	await prompt.completed

	await dialogue.say("Great. Now for the fun part.")

	dialogue.tell("Press E to record, move around, then press E again to stop.")
	clone_manager.enabled = true
	clone_manager.recording_changed.connect(_on_recording_changed)
	clone_manager.slots_changed.connect(_on_slots_changed)
	prompt.open(player, [
		{"key": "E", "caption": "Record"},
		{"key": "E", "caption": "Stop"},
	])
	await prompt.completed

	clone_manager.recording_changed.disconnect(_on_recording_changed)
	clone_manager.slots_changed.disconnect(_on_slots_changed)

	await dialogue.say("See? Your clone repeats every move you made.")
	await dialogue.say("Clones are solid, so you can stand on them to reach high places.")
	await dialogue.say("You can keep up to 4. Hover an icon at the bottom right to delete one.")
	await dialogue.say("Blue switches open doors. Let a clone hold one for you.")
	await dialogue.say("Good luck!")

	dialogue.close()
	finished.emit()

	guide.look_target = null
	guide.walk_to(exit_x)
	await guide.arrived

	guide.queue_free()

func _on_recording_changed(is_recording: bool) -> void:
	if is_recording:
		prompt.complete(0)

func _on_slots_changed(states: Array[bool]) -> void:
	if states.has(true):
		prompt.complete(1)
