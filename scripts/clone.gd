class_name Clone
extends AnimatableBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var frames: Array[RecordedFrame] = []
var frame_index: int = 0

func setup(recorded_frames: Array[RecordedFrame]) -> void:
	frames = recorded_frames.duplicate()
	frame_index = 0
	
	if frames.is_empty():
		return
		
	_apply_frame(frames[0])
	reset_physics_interpolation()
	
	show()
		
func _physics_process(_delta: float) -> void:
	if frames.is_empty():
		return
	
	_apply_frame(frames[frame_index])
	
	frame_index += 1
	
	if frame_index >= frames.size():
		frame_index = 0


func _apply_frame(data: RecordedFrame) -> void:
	global_position = data.position
	
	sprite.animation = data.animation
	sprite.flip_h = data.flip_h
	
	sprite.pause()
	sprite.set_frame_and_progress(
		data.frame, data.frame_progress
	)
	
	
	
	
