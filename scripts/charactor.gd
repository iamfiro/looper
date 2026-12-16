extends CharacterBody2D

const SPEED := 60
const JUMP_VELOCITY := -250.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var clone_sprite_frames: SpriteFrames

var original_sprite_frames: SpriteFrames
var recording_start_position: Vector2
var recording_start_velocity: Vector2

var recording_ghost: AnimatedSprite2D
var can_move: bool = true
var can_jump: bool = true
var dropping: bool = false

signal frame_updated(frame: RecordedFrame)
signal drop_finished

func _ready() -> void:
	original_sprite_frames = sprite.sprite_frames
	
func enter_recording_mode() -> void:
	if clone_sprite_frames == null:
		push_error("not assign")
		return
		
	recording_start_position = global_position
	recording_start_velocity = velocity
	
	recording_ghost = sprite.duplicate() as AnimatedSprite2D
	
	get_parent().add_child(recording_ghost)
	
	recording_ghost.global_transform = sprite.global_transform
	recording_ghost.pause()
	recording_ghost.modulate.a = 0.3
	
	sprite.sprite_frames = clone_sprite_frames
	sprite.modulate.a = 1.0
	sprite.show()
	sprite.play("jump")
	
	_drop_in()
	
	print(clone_sprite_frames.get_animation_names())

func _drop_in() -> void:
	dropping = true
	velocity = Vector2.ZERO
	sprite.position.y = -24
	sprite.modulate.a = 0.0
	
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 1.0, 0.15)
	tween.parallel().tween_property(sprite, "position:y", 0.0, 0.3) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(_on_drop_landed)
	tween.tween_property(sprite, "scale", Vector2(1.3, 0.7), 0.05)
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.15) \
		.set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)

func _on_drop_landed() -> void:
	dropping = false
	drop_finished.emit()
	
func exit_recording_mode() -> void:
	global_position = recording_start_position
	velocity = recording_start_velocity
	
	reset_physics_interpolation()
	
	sprite.position = Vector2.ZERO
	sprite.scale = Vector2.ONE
	sprite.modulate.a = 1.0
	sprite.sprite_frames = original_sprite_frames
	
	sprite.play("idle")
	
	if is_instance_valid(recording_ghost):
		recording_ghost.queue_free()
		recording_ghost = null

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

	if can_jump and not dropping and Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY / 1.5
		
	var direction := 0.0
	
	if can_move and not dropping:
		direction = Input.get_axis("move_left", "move_right")
	
	if direction != 0.0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		
	move_and_slide()
	
	if not dropping:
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
