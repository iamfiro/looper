extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

func _ready() -> void:
	visible = true
	color_rect.material.set_shader_parameter("rec_amount", 0.0)

func set_recording(value: bool) -> void:
	color_rect.material.set_shader_parameter("rec_amount", 1.0 if value else 0.0)
