class_name PressurePlate
extends Area2D

signal changed(is_pressed: bool)

@onready var sprite: Sprite2D = $Sprite2D

var pressed: bool = false
var count: int = 0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(_body: Node2D) -> void:
	count += 1
	_update()

func _on_body_exited(_body: Node2D) -> void:
	count -= 1
	_update()

func _update() -> void:
	var value := count > 0

	if value == pressed:
		return

	pressed = value
	sprite.position.y = 2 if pressed else 0
	changed.emit(pressed)
