extends Minigame

@export var cyberfrog_scene:PackedScene
@export var frog_scene:PackedScene
@export var island_radius:float
@export var scope:Scope


func start():
	# spawn regular frogs and cyberfrog
	var num_frogs = 5 + int(difficulty * 5)
	for i in num_frogs:
		var frog:Frog = _spawn_frog(frog_scene, island_radius)
		frog.hop_timer.wait_time = 1.0 + randf() * 4.0
		frog.hop_timer.start(randf() * frog.hop_timer.wait_time)
		frog.connect("clicked", func():
			lose()
			frog.queue_free()
		)

	var cyberfrog:Frog = _spawn_frog(cyberfrog_scene, island_radius)
	cyberfrog.hop_timer.wait_time = max(5-difficulty/2, 1)
	cyberfrog.hop_timer.start()
	cyberfrog.connect("clicked", func():
		win()
		cyberfrog.explode()
	)

	# hide mouse
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func complete():
	# unhide mouse
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_action_pressed("primary") and event.pressed and not has_ended:
		scope.shoot()

func _spawn_frog(frog_scene_to_spawn:PackedScene, radius:float) -> Frog:
	# pick a random location to spawn
	var angle = randf() * TAU
	var r = radius * sqrt(randf())
	var pos = Vector3(r * cos(angle), 0, r * sin(angle))

	# spawn frog
	var frog_instance:Frog = frog_scene_to_spawn.instantiate()
	add_child(frog_instance)
	frog_instance.position = pos
	frog_instance.rotation.y = randf() * TAU
	frog_instance.max_radius = radius
	return frog_instance
