class_name CloneManager
extends Node

signal slots_changed(states: Array[bool])
signal recording_changed(is_recording: bool)

const CLONE_SCENE = preload("res://scene/clone.tscn")

@export var max_clones: int = 4
@export var player: CharacterBody2D
@export var clone_container: Node2D

var enabled: bool = true
var is_recording: bool = false
var is_starting: bool = false

var recorded_frames: Array[RecordedFrame] = []
var clones: Array[Clone] = []


func _ready() -> void:
	clones.resize(max_clones)
	player.frame_updated.connect(_on_player_frame)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or is_starting:
		return

	if event.is_action_pressed("record_clone"):
		if is_recording:
			stop_recording()
		else:
			start_recording()


func start_recording() -> void:
	print("Recording started")
	if _find_empty_slot() == -1:
		return
		
	player.enter_recording_mode()
	
	is_starting = true
	
	if player.dropping:
		await player.drop_finished
		
	is_starting = false

	recorded_frames.clear()
	recorded_frames.append(player.capture_frame())

	is_recording = true
	recording_changed.emit(true)


func stop_recording() -> void:
	print("recording stopped")
	print("recorded frames: ", recorded_frames.size())
	is_recording = false
	recording_changed.emit(false)
	
	player.exit_recording_mode()

	if recorded_frames.size() < 2:
		return

	var slot := _find_empty_slot()

	if slot == -1:
		return

	var clone := CLONE_SCENE.instantiate() as Clone
	
	clone.hide()
	
	clone.position = clone_container.to_local(
		recorded_frames[0].position
	)

	clone_container.add_child(clone)
	clone.setup(recorded_frames)

	clones[slot] = clone

	recorded_frames.clear()
	slots_changed.emit(get_slot_states())


func _on_player_frame(data: RecordedFrame) -> void:
	if is_recording:
		recorded_frames.append(data)


func remove_clone(index: int) -> void:
	if index < 0 or index >= clones.size():
		return

	if not is_instance_valid(clones[index]):
		return

	clones[index].queue_free()
	clones[index] = null

	slots_changed.emit(get_slot_states())


func _find_empty_slot() -> int:
	for i in range(clones.size()):
		if not is_instance_valid(clones[i]):
			return i

	return -1


func get_slot_states() -> Array[bool]:
	var states: Array[bool] = []

	for clone in clones:
		states.append(is_instance_valid(clone))

	return states
