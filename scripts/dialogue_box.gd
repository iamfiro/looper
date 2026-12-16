class_name DialogueBox
extends CanvasLayer

signal advanced

@onready var bubble: Control = $Bubble
@onready var panel: PanelContainer = $Bubble/Panel
@onready var text_label: Label = $Bubble/Panel/VBoxContainer/Text
@onready var hint_label: Label = $Bubble/Hint

var target: Node2D
var waiting: bool = false
var typing_tween: Tween

func _ready() -> void:
	hide()

func open(p_target: Node2D) -> void:
	target = p_target
	text_label.text = ""
	show()

	bubble.scale = Vector2(0.6, 0.6)
	create_tween().tween_property(bubble, "scale", Vector2.ONE, 0.2) \
		.set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)

func close() -> void:
	waiting = false
	target = null
	hide()

func say(line: String) -> void:
	waiting = true
	_type(line)
	await advanced
	waiting = false

func tell(line: String) -> void:
	waiting = false
	_type(line)

func _type(line: String) -> void:
	text_label.text = line
	text_label.visible_ratio = 0.0
	hint_label.modulate.a = 0.0

	if typing_tween:
		typing_tween.kill()

	typing_tween = create_tween()
	typing_tween.tween_property(text_label, "visible_ratio", 1.0, line.length() / 40.0)
	typing_tween.finished.connect(_show_hint)

func _show_hint() -> void:
	hint_label.modulate.a = 1.0 if waiting else 0.0

func _process(_delta: float) -> void:
	if not visible or not is_instance_valid(target):
		return

	panel.reset_size()
	hint_label.reset_size()

	panel.position = Vector2(-panel.size.x / 2, -8 - panel.size.y)
	hint_label.position = Vector2(panel.size.x / 2 - hint_label.size.x, -4)

	var screen := get_viewport().get_visible_rect().size
	var half := panel.size.x / 2 + 12
	var pos := target.get_global_transform_with_canvas().origin + Vector2(0, -32)

	bubble.position = pos.clamp(
		Vector2(half, panel.size.y + 20),
		Vector2(screen.x - half, screen.y - 30)
	)

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not waiting:
		return

	var clicked := false
	
	if event is InputEventMouseButton:
		clicked = event.pressed and event.button_index == MOUSE_BUTTON_LEFT

	if not (event.is_action_pressed("ui_accept") or clicked):
		return

	get_viewport().set_input_as_handled()

	if text_label.visible_ratio < 1.0:
		typing_tween.kill()
		text_label.visible_ratio = 1.0
		_show_hint()
	else:
		advanced.emit()
