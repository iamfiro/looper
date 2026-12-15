class_name DialogueBox
extends CanvasLayer

signal advanced

const CHARS_PER_SECOND := 40.0
const TAIL_HEIGHT := 8.0
const SCREEN_MARGIN := 12.0
const HINT_GAP := 4.0

@export var head_offset: Vector2 = Vector2(0, -32)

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
	text_label.text = ""
	target = p_target
	show()

	bubble.scale = Vector2(0.6, 0.6)

	var tween := create_tween()
	tween.tween_property(bubble, "scale", Vector2.ONE, 0.2) \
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
	typing_tween.tween_property(
		text_label, "visible_ratio", 1.0, line.length() / CHARS_PER_SECOND
	)
	typing_tween.finished.connect(_show_hint)

func _show_hint() -> void:
	hint_label.modulate.a = 1.0 if waiting else 0.0

func _process(_delta: float) -> void:
	if not visible or not is_instance_valid(target):
		return

	panel.reset_size()
	panel.position = Vector2(-panel.size.x / 2.0, -TAIL_HEIGHT - panel.size.y)
	
	hint_label.reset_size()
	hint_label.position = Vector2(
		panel.size.x / 2.0 - hint_label.size.x,
		-TAIL_HEIGHT + HINT_GAP
	)

	var screen := get_viewport().get_visible_rect().size
	var half_width := panel.size.x / 2.0 + SCREEN_MARGIN
	var tip := target.get_global_transform_with_canvas().origin + head_offset

	bubble.position = tip.clamp(
		Vector2(half_width, panel.size.y + TAIL_HEIGHT + SCREEN_MARGIN),
		Vector2(screen.x - half_width, screen.y - SCREEN_MARGIN - hint_label.size.y)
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
