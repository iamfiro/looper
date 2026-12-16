class_name PressurePlate
extends Area2D

signal changed(is_pressed: bool)

@onready var sprite: Sprite2D = $Sprite2D

var pressed: bool = false

func _physics_process(_delta: float) -> void:
	var value := has_overlapping_bodies()

	if value == pressed:
		return

	pressed = value
	sprite.position.y = 2 if pressed else 0
	changed.emit(pressed)
