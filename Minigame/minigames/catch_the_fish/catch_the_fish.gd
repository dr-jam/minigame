extends Minigame

# fish speed, gets faster w/ difficulty
var speed: float = 250.0
var direction: float = 1.0
var catch_radius: float = 60.0

@onready var fish: Sprite2D = $Fish

func start() -> void:
	instruction = "Catch the fish!"
	speed = 250.0 * difficulty
	direction = 1.0
	# random height so its not the same every time
	fish.position = Vector2(150, randf_range(150, 570))

func run() -> void:
	if has_ended:
		return
	# swim left/right
	fish.position.x += speed * direction * get_physics_process_delta_time()
	# turn around at the edges
	if fish.position.x > 1130:
		direction = -1.0
	elif fish.position.x < 150:
		direction = 1.0
	fish.flip_h = direction < 0
	# click near fish = win, click the water = lose
	if Input.is_action_just_pressed("primary"):
		if fish.global_position.distance_to(fish.get_global_mouse_position()) < catch_radius:
			win()
		else:
			lose()
