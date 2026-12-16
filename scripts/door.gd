class_name Door
extends StaticBody2D

@export var plates: Array[PressurePlate] = []
@export_file("*.tscn") var next_level: String

@onready var sprite: Sprite2D = $Sprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var entrance: Area2D = $Entrance

var is_open: bool = false
var leaving: bool = false

func _ready() -> void:
	for plate in plates:
		plate.changed.connect(_on_plate_changed)

	_set_open(plates.is_empty())

func _physics_process(_delta: float) -> void:
	if leaving or not is_open or next_level == "":
		return

	for body in entrance.get_overlapping_bodies():
		if body.recording_ghost == null:
			_leave(body)
			return

func _on_plate_changed(_pressed: bool) -> void:
	for plate in plates:
		if not plate.pressed:
			_set_open(false)
			return

	_set_open(true)

func _set_open(value: bool) -> void:
	is_open = value
	sprite.region_rect.position.x = 120 if is_open else 104
	shape.set_deferred("disabled", is_open or next_level != "")

func _leave(player: Node2D) -> void:
	leaving = true
	player.can_move = false
	player.can_jump = false

	var tween := create_tween()
	tween.tween_property(player, "modulate:a", 0.0, 0.3)
	await tween.finished

	get_tree().change_scene_to_file(next_level)
