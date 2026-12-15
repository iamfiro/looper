class_name Guide
extends CharacterBody2D

signal arrived

const SPEED := 60
const JUMP_VELOCITY := -200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var target_x: float
var moving: bool = false
var look_target: Node2D

func walk_to(x: float) -> void:
	target_x = x
	moving = true

func face(x: float) -> void:
	sprite.flip_h = x < global_position.x

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta / pow(1.5, 2)

	var direction := 0.0

	if moving:
		var distance := target_x - global_position.x

		if absf(distance) <= 1.0:
			moving = false
			arrived.emit()
		else:
			direction = signf(distance)

	velocity.x = direction * SPEED

	move_and_slide()

	if direction != 0.0 and is_on_wall() and is_on_floor():
		velocity.y = JUMP_VELOCITY / 1.5

	_update_animation(direction)

func _update_animation(direction: float) -> void:
	if direction < 0.0:
		sprite.flip_h = true
	elif direction > 0.0:
		sprite.flip_h = false
	elif is_instance_valid(look_target):
		face(look_target.global_position.x)

	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0.0:
		sprite.play("walk")
	else:
		sprite.play("idle")
