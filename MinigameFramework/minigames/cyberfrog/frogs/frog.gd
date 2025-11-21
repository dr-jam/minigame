class_name Frog
extends RigidBody3D


@export var hop_horizontal_impulse:float
@export var hop_vertical_impulse:float

@onready var hop_timer:Timer = $HopTimer

var max_radius:float


signal clicked()


func _ready():
	input_ray_pickable = true
	hop_timer.connect("timeout", hop)


func _physics_process(_delta: float) -> void:
	# clamp pos within max_radius
	var dist = Vector2(position.x, position.z)
	if dist.length() > max_radius:
		dist = dist.normalized() * max_radius
		position = Vector3(dist.x, position.y, dist.y)



func _input_event(camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.is_action_pressed("primary"):
		if camera.name == "ScopeCamera":
			emit_signal("clicked")


func hop():
	if position.y < 0.1: # check on floor
		var angle = randf() * TAU
		linear_velocity = Vector3(hop_horizontal_impulse * sin(angle), hop_vertical_impulse, hop_horizontal_impulse * cos(angle))
		rotation.y = angle


func explode():
	# TODO: add explosion vfx
	pass
	queue_free()
