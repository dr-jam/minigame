extends TextureRect


@export var _scope_cam:Camera3D

@onready var _scope_viewport := $ScopeViewport


func _ready():
	# set up scope
	_scope_viewport.world_3d = get_viewport().world_3d
	_scope_viewport.physics_object_picking = true
	_scope_cam.reparent(_scope_viewport)
	_scope_cam.current = true
	texture = _scope_viewport.get_texture()


func _process(_delta: float) -> void:
	var viewport := get_viewport()
	var mouse_pos:Vector2 = viewport.get_mouse_position()
	var main_cam: Camera3D = viewport.get_camera_3d()
	_scope_cam.global_basis = main_cam.global_basis

	# center scope on mouse
	position = mouse_pos - Vector2(_scope_viewport.size.x, _scope_viewport.size.y)/2

	# raycast from main cam to cursor
	var from: Vector3 = main_cam.project_ray_origin(mouse_pos)
	var dir:  Vector3 = main_cam.project_ray_normal(mouse_pos)
	var to:   Vector3 = from + dir * 10000.0
	var space_state := main_cam.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	var hit := space_state.intersect_ray(query)
	var hit_pos: Vector3 = hit.position if hit else to

	# move scope cam to point at hit pos
	var dist_hit_to_plane:float = dir.dot(hit_pos - from)
	_scope_cam.global_position = hit_pos + main_cam.basis.z * dist_hit_to_plane


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_action_pressed("primary") and event.pressed:
		# raycast out of scope camera and detect frogs
		var origin: Vector3 = _scope_cam.global_position
		var dir: Vector3 = -_scope_cam.global_transform.basis.z
		var max_dist: float = 10000.0

		var space_state := _scope_cam.get_world_3d().direct_space_state
		var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * max_dist)
		var result := space_state.intersect_ray(query)
		if result:
			var collider:CollisionObject3D = result.get("collider")
			if collider and collider.has_signal("clicked"):
				collider.emit_signal("clicked")
