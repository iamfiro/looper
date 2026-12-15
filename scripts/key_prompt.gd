class_name KeyPrompt
extends CanvasLayer

signal completed

const KEY_COLOR := Color(1, 1, 1, 1)
const KEY_SHADOW := Color(0.8, 0.76, 0.72, 1)
const DONE_COLOR := Color(0.16078432, 0.6784314, 1, 1)
const DONE_SHADOW := Color(0.11372549, 0.16862746, 0.3254902, 1)
const TEXT_COLOR := Color(0.3882353, 0.35686275, 0.32156864, 1)
const SCREEN_MARGIN := 12.0

@export var head_offset: Vector2 = Vector2(0, -36)

@onready var root: Control = $Root
@onready var container: HBoxContainer = $Root/HBoxContainer

var target: Node2D
var actions: Array[StringName] = []
var done: Array[bool] = []
var keys: Array[PanelContainer] = []
var key_labels: Array[Label] = []
var key_styles: Array[StyleBoxFlat] = []

func _ready() -> void:
	hide()

func open(p_target: Node2D, items: Array[Dictionary]) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	actions.clear()
	done.clear()
	keys.clear()
	key_labels.clear()
	key_styles.clear()

	target = p_target

	for item in items:
		_create_key(item["key"], item["caption"])
		actions.append(StringName(item.get("action", &"")))
		done.append(false)

	root.modulate.a = 0.0
	show()

	var tween := create_tween()
	tween.tween_property(root, "modulate:a", 1.0, 0.2)

func complete(index: int) -> void:
	if index < 0 or index >= done.size() or done[index]:
		return

	done[index] = true

	key_styles[index].bg_color = DONE_COLOR
	key_styles[index].border_color = DONE_SHADOW
	key_labels[index].add_theme_color_override("font_color", KEY_COLOR)

	var key := keys[index]
	key.pivot_offset = key.size / 2.0
	key.scale = Vector2(1.3, 1.3)

	var tween := create_tween()
	tween.tween_property(key, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)

	if not done.has(false):
		_finish()

func _finish() -> void:
	await get_tree().create_timer(0.6).timeout

	var tween := create_tween()
	tween.tween_property(root, "modulate:a", 0.0, 0.25)
	await tween.finished

	hide()
	completed.emit()

func _create_key(text: String, caption: String) -> void:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)

	var style := StyleBoxFlat.new()
	style.bg_color = KEY_COLOR
	style.border_color = KEY_SHADOW
	style.border_width_bottom = 3
	style.set_corner_radius_all(6)

	var key := PanelContainer.new()
	key.custom_minimum_size = Vector2(32, 32)
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key.add_theme_stylebox_override("panel", style)

	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", TEXT_COLOR)

	var caption_label := Label.new()
	caption_label.text = caption
	caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_label.add_theme_font_size_override("font_size", 10)
	caption_label.add_theme_color_override("font_color", TEXT_COLOR)

	key.add_child(label)
	box.add_child(key)
	box.add_child(caption_label)
	container.add_child(box)

	keys.append(key)
	key_labels.append(label)
	key_styles.append(style)

func _process(_delta: float) -> void:
	if not visible:
		return

	for i in range(actions.size()):
		if actions[i] == &"" or done[i]:
			continue

		var held := Input.is_action_pressed(actions[i])
		keys[i].modulate = Color(0.85, 0.85, 0.85) if held else Color.WHITE

		if Input.is_action_just_pressed(actions[i]):
			keys[i].modulate = Color.WHITE
			complete(i)

	if not is_instance_valid(target):
		return

	container.reset_size()

	var screen := get_viewport().get_visible_rect().size
	var tip := target.get_global_transform_with_canvas().origin + head_offset

	root.position = (tip - Vector2(container.size.x / 2.0, container.size.y)).clamp(
		Vector2(SCREEN_MARGIN, SCREEN_MARGIN),
		screen - container.size - Vector2(SCREEN_MARGIN, SCREEN_MARGIN)
	)
