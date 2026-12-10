extends TextureRect
class_name CloneStatusIcon

signal delete_requested

@onready var delete_button: Button = $DeleteButton

var active: bool = false

func _ready() -> void:
	delete_button.hide()
	delete_button.pressed.connect(_on_delete_pressed)
	
func set_active(value: bool) -> void:
	active = value
	modulate.a = 1.0 if active else 0.25
	
	if not active:
		delete_button.hide()
		
func _process(_delta: float) -> void:
	var hovered := Rect2(Vector2.ZERO, size).has_point(
		get_local_mouse_position()
	)
	
	delete_button.visible = active and hovered
	
func _on_delete_pressed() -> void:
	delete_requested.emit()
