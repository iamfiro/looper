class_name Door
extends StaticBody2D

@export var plate: PressurePlate

@onready var sprite: Sprite2D = $Sprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	plate.changed.connect(_on_plate_changed)

func _on_plate_changed(pressed: bool) -> void:
	sprite.region_rect.position.x = 120 if pressed else 104
	shape.set_deferred("disabled", pressed)
