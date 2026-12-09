class_name RecordedFrame
extends RefCounted

var position: Vector2
var animation: StringName
var flip_h: bool
var frame: int
var frame_progress: float

func _init(
	p_position: Vector2,
	p_animation: StringName,
	p_flip_h: bool,
	p_frame: int,
	p_frame_progress: float,
) -> void:
	position = p_position
	animation = p_animation
	flip_h = p_flip_h
	frame = p_frame
	frame_progress = p_frame_progress
