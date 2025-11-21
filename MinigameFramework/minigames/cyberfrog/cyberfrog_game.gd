extends Minigame

@export var cyberfrog_scene:PackedScene
@export var frog_scene:PackedScene
@export var island_radius:float

func start():
	# spawn regular frogs and cyberfrog
	var num_frogs = int(difficulty * 10)
	for i in num_frogs:
		var frog:Frog = _spawn_frog(frog_scene, island_radius)
		frog.connect("clicked", func():
			lose()
		)

	var cyberfrog:Frog = _spawn_frog(cyberfrog_scene, island_radius)
	cyberfrog.connect("clicked", func():
		win()
		cyberfrog.explode()
	)


func _spawn_frog(frog_scene_to_spawn:PackedScene, radius:float) -> Frog:
	# pick a random location to spawn
	var angle = randf() * TAU
	var r = radius * sqrt(randf())
	var pos = Vector2(r * cos(angle), r * sin(angle))

	# spawn frog
	var frog_instance:Frog = frog_scene_to_spawn.instantiate()
	add_child(frog_instance)
	frog_instance.global_position = Vector3(pos.x, 0, pos.y)
	frog_instance.global_rotation.y = randf() * TAU
	return frog_instance
