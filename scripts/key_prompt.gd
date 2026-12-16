class_name KeyPrompt
extends CanvasLayer

signal completed

@onready var root: Control = $Root
@onready var container: HBoxContainer = $Root/HBoxContainer

var target: Node2D
var keys: Array[PanelContainer] = []
var actions: Array[StringName] = []
var done: Array[bool] = []

func _ready() -> void:
	hide()

func open(p_target: Node2D, items: Array[Dictionary]) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	keys.clear()
	actions.clear()
	done.clear()

	target = p_target

	for item in items:
		keys.append(_create_key(item["key"], item["caption"]))
		actions.append(StringName(item.get("action", "")))
		done.append(false)

	root.modulate.a = 0.0
	show()
	create_tween().tween_property(root, "modulate:a", 1.0, 0.2)

func complete(index: int) -> void:
	if done[index]:
		return

	done[index] = true

	var key := keys[index]
	var style := key.get_theme_stylebox("panel") as StyleBoxFlat

	style.bg_color = Color(0.16, 0.68, 1.0)
	style.border_color = Color(0.11, 0.17, 0.33)
	key.get_child(0).add_theme_color_override("font_color", Color.WHITE)

	key.pivot_offset = key.size / 2
	key.scale = Vector2(1.3, 1.3)

	create_tween().tween_property(key, "scale", Vector2.ONE, 0.25) \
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

func _create_key(text: String, caption: String) -> PanelContainer:
	var style := StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.border_color = Color(0.8, 0.76, 0.72)
	style.border_width_bottom = 3
	style.set_corner_radius_all(6)

	var key := PanelContainer.new()
	key.custom_minimum_size = Vector2(32, 32)
	key.add_theme_stylebox_override("panel", style)

	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(0.39, 0.36, 0.32))
	key.add_child(label)

	var caption_label := Label.new()
	caption_label.text = caption
	caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_label.add_theme_font_size_override("font_size", 10)
	caption_label.add_theme_color_override("font_color", Color(0.39, 0.36, 0.32))

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.add_child(key)
	box.add_child(caption_label)
	container.add_child(box)

	return key

func _process(_delta: float) -> void:
	if not visible:
		return

	for i in range(keys.size()):
		if actions[i] == &"" or done[i]:
			continue

		keys[i].modulate = Color(0.85, 0.85, 0.85) if Input.is_action_pressed(actions[i]) else Color.WHITE

		if Input.is_action_just_pressed(actions[i]):
			keys[i].modulate = Color.WHITE
			complete(i)

	if not is_instance_valid(target):
		return

	container.reset_size()

	var screen := get_viewport().get_visible_rect().size
	var pos := target.get_global_transform_with_canvas().origin
	pos += Vector2(-container.size.x / 2, -36 - container.size.y)

	root.position = pos.clamp(Vector2(12, 12), screen - container.size - Vector2(12, 12))
