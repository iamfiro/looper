extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var direction: int = 1
@export var speed: float = 120.0
@export var jump_velocity: float = -450.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	velocity.x = direction * speed 
	
	move_and_slide()

	if is_on_wall() and is_on_floor():
		velocity.y = jump_velocity
		
	check_screen_boundary()
	update_animation()

func check_screen_boundary() -> void:
	var screen_position := get_global_transform_with_canvas().origin
	var screen_width := get_viewport_rect().size.x
	
	if screen_position.x <= 20:
		direction = 1
		
	elif screen_position.x >= screen_width - 20:
		direction = -1

func update_animation() -> void:
	sprite.flip_h = direction < 0
	
	if not is_on_floor():
		sprite.play("jump")
	elif abs(get_real_velocity().x) > 1.0:
		sprite.play("walk")
	else:
		sprite.play("walk")
