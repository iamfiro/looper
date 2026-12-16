class_name JumpPad
extends Area2D

@export var power: float = 240.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if body.velocity.y < 0.0:
			return

		body.velocity.y = -power

	_bounce()

func _bounce() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.3, 0.5), 0.05)
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_ELASTIC) \
		.set_ease(Tween.EASE_OUT)
