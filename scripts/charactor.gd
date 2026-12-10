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
	
)
