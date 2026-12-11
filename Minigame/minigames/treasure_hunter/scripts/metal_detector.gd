class_name TreasurePlayer
extends CharacterBody2D

@export var max_speed: float = 420.0
@export var acceleration: float = 1200.0
@export var friction: float = 1400.0
@export var bounds_left: float = 80.0
@export var bounds_right: float = 1200.0
@export var bounds_top: float = 80.0
@export var bounds_bottom: float = 640.0
@export var stop_distance: float = 8.0

var input_enabled: bool = true


func reset_motion() -> void:
	velocity = Vector2.ZERO
	input_enabled = true


func disable_input() -> void:
	input_enabled = false
	velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if input_enabled:
		var to_mouse: Vector2 = get_global_mouse_position() - global_position
		if to_mouse.length() > stop_distance:
			dir = to_mouse.normalized()

	if dir != Vector2.ZERO:
		velocity = velocity.move_toward(dir * max_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()
	global_position.x = clampf(global_position.x, bounds_left, bounds_right)
	global_position.y = clampf(global_position.y, bounds_top, bounds_bottom)
