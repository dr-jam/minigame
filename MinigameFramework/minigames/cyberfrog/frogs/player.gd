extends Frog

@export var rotate_speed: float
@export var max_angle: float

func _process(delta: float) -> void:
	var vp := get_viewport()
	var mouse_x := vp.get_mouse_position().x
	var width := vp.get_visible_rect().size.x

	var t := (mouse_x / width) * 2.0 - 1.0
	var target_rot := deg_to_rad(max_angle) * -t

	var new_y := lerp_angle(rotation.y, target_rot, rotate_speed * delta)

	rotation.y = new_y
