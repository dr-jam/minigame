class_name Frog
extends CharacterBody3D

signal clicked()


func _ready():
	input_ray_pickable = true


func _input_event(_camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		if event.is_action_pressed("primary"):
			emit_signal("clicked")


func explode():
	# TODO: add explosion vfx
	pass
	queue_free()
