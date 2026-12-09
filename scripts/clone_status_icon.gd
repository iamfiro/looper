extends TextureRect
class_name CloneStatusIcon

func set_active(active: bool) -> void:
	modulate.a = 1.0 if active else 0.25
