class_name RecIndicator
extends CanvasLayer

@onready var frame: Control = $Frame
@onready var label: Label = $Frame/Label

var elapsed: float = 0.0

func _ready() -> void:
	frame.draw.connect(_draw_frame)
	hide()

func set_recording(value: bool) -> void:
	elapsed = 0.0
	visible = value

func _process(delta: float) -> void:
	if not visible:
		return

	elapsed += delta

	var seconds := int(elapsed)
	label.text = "REC  %02d:%02d" % [seconds / 60, seconds % 60]

	frame.queue_redraw()

func _draw_frame() -> void:
	var w := frame.size.x
	var h := frame.size.y

	_draw_corner(Vector2(56, 56), 1, 1)
	_draw_corner(Vector2(w - 56, 56), -1, 1)
	_draw_corner(Vector2(56, h - 56), 1, -1)
	_draw_corner(Vector2(w - 56, h - 56), -1, -1)

	if fmod(elapsed, 1.0) < 0.5:
		var dot := label.position + Vector2(-15, label.size.y / 2)
		frame.draw_circle(dot, 7, Color(1, 0, 0.3))

func _draw_corner(point: Vector2, x: int, y: int) -> void:
	var color := Color(1, 1, 1, 0.8)

	frame.draw_line(point, point + Vector2(36 * x, 0), color, 3)
	frame.draw_line(point, point + Vector2(0, 36 * y), color, 3)
