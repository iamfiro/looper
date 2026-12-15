extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

var rec_tween: Tween

func _ready() -> void:
	visible = true
	color_rect.material.set_shader_parameter("rec_amount", 0.0)

func set_recording(value: bool) -> void:
	if rec_tween:
		rec_tween.kill()

	rec_tween = create_tween()
	rec_tween.tween_property(
		color_rect.material, "shader_parameter/rec_amount", 1.0 if value else 0.0, 0.25
	)
