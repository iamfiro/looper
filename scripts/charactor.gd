extends CharacterBody2D

const SPEED := 60
const JUMP_VELOCITY := -200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

signal frame_updated(frame: RecordedFrame)

func capture_frame() -> RecordedFrame:
	return RecordedFrame.new(
		global_position,
		sprite.animation,
		sprite.flip_h,
		sprite.frame,
		sprite.frame_progress
	)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta / pow(1.5, 2)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY / 1.5
		
	var direction := Input.get_axis("move_left", "move_right")
	
	if direction != 0.0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		
	move_and_slide()
	_update_animation(direction)
	
	frame_updated.emit(capture_frame())
	
func _update_animation(direction: float) -> void:
	if direction < 0.0:
		sprite.flip_h = true
	elif direction > 0.0:
		sprite.flip_h = false
		
	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0.0:
		sprite.play("walk")
	else:
		sprite.play("idle")
