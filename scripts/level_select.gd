extends Control

@export var level_texture: Texture2D
@export var level_count: int = 4

@onready var container: HBoxContainer = $LevelList/HBoxContainer

func _ready() -> void:
	container.add_theme_constant_override("separation", 24)
	
	for i in range(1, level_count, + 1):
		create_level_button(i)
		
func create_level_button(level: int) -> void:
	var button := TextureButton.new()
	
	button.texture_normal = level_texture
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = Vector2(150, 150)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	button.mouse_entered.connect(func():
		button.modulate.a = 0.7
	)
	
	button.mouse_exited.connect(func():
		button.modulate.a = 1.0
	)

	container.add_child(button)
	
	var label := Label.new()
	
	label.text = str(level)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 56)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	button.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	button.pressed.connect(_on_level_pressed.bind(level))
	
func _on_level_pressed(level: int) -> void:
	get_tree().change_scene_to_file("res://scene/level/level_" + str(level) + ".tscn")
