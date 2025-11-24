extends Minigame

@export var cyberfrog_scene:PackedScene
@export var frog_scene:PackedScene
@export var island_radius:float

@export var scope:Scope
@export var gun_audio:AudioStreamPlayer2D
@export var player_max_angle:float

@export var explosion_scene:PackedScene
@export var explosion_audio:AudioStreamPlayer2D
@export var player_frog:Frog


func start():
	# spawn regular frogs and cyberfrog
	var num_frogs = 5 + int(difficulty * 5)
	for i in num_frogs:
		var frog:Frog = _spawn_frog(frog_scene, island_radius)
		frog.hop_timer.wait_time = 1.0 + randf() * 4.0
		frog.hop_timer.start(randf() * frog.hop_timer.wait_time)
		frog.connect("clicked", func():
			lose()
			_spawn_explosion(frog.global_position)
			frog.queue_free()
			_spawn_explosion(player_frog.global_position)
			explosion_audio.play()
			player_frog.get_node("FrogModel").queue_free()
		)

	var cyberfrog:Frog = _spawn_frog(cyberfrog_scene, island_radius)
	cyberfrog.hop_timer.wait_time = max(5-difficulty/2, 1)
	cyberfrog.hop_timer.start()
	cyberfrog.connect("clicked", func():
		win()
		_spawn_explosion(cyberfrog.global_position)
		explosion_audio.play()
		cyberfrog.queue_free()
	)

	# hide mouse
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _process(_delta:float) -> void:
	if not has_ended:
		_rotate_player()


func complete():
	# unhide mouse
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_action_pressed("primary") and event.pressed and not has_ended:
		scope.shoot()
		var muzzle:Node3D = player_frog.get_node("GunModel/Muzzle")
		_spawn_explosion(muzzle.global_position)
		gun_audio.play()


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


func _spawn_explosion(pos:Vector3):
	var explosion:AnimatedSprite3D = explosion_scene.instantiate()
	get_parent().add_child(explosion)
	explosion.global_position = pos
	explosion.animation_finished.connect(explosion.queue_free)
	explosion.play()


func _rotate_player():
	var vp := get_viewport()
	var mouse_x := vp.get_mouse_position().x
	var width := vp.get_visible_rect().size.x
	var t := (mouse_x / width) * 2.0 - 1.0
	player_frog.global_rotation.y = deg_to_rad(player_max_angle) * -t
