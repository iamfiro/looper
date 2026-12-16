class_name JumpPad
extends Area2D

@export var power: float = 240.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	body.velocity.y = -power
