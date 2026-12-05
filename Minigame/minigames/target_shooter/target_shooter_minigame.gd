extends Minigame

const FIELD_SIZE := Vector2(1280, 720)
const TOP_MARGIN := 70.0
const BASE_TARGETS := 4
const MAX_TARGETS := 16
const BASE_RADIUS := 46.0
const MIN_RADIUS := 20.0
const BASE_SPEED := 170.0
const MAX_SPEED := 620.0

class Target:
	var pos: Vector2
	var vel: Vector2
	var radius: float

var targets: Array[Target] = []
var effects: Array[Dictionary] = []
var total_targets: int = 0

@onready var field: Node2D = $Field


func start() -> void:
	targets.clear()
	effects.clear()
	countdown_time = 5.0

	if not field.draw.is_connected(_draw_field):
		field.draw.connect(_draw_field)

	var d: float = maxf(difficulty, 0.5)
	total_targets = clampi(roundi(BASE_TARGETS * d), 3, MAX_TARGETS)
	var radius: float = clampf(BASE_RADIUS / sqrt(d), MIN_RADIUS, BASE_RADIUS)
	var speed: float = clampf(BASE_SPEED * (0.5 + 0.5 * d), 80.0, MAX_SPEED)

	var mouse: Vector2 = field.get_local_mouse_position()
	for i in range(total_targets):
		var target := Target.new()
		target.radius = radius
		target.pos = _random_spawn(radius, mouse)
		target.vel = Vector2.from_angle(randf() * TAU) * speed * randf_range(0.8, 1.2)
		targets.append(target)


func run() -> void:
	var dt: float = get_physics_process_delta_time()
	_update_effects(dt)
	if has_ended:
		field.queue_redraw()
		return

	_move_targets(dt)
	if Input.is_action_just_pressed("primary"):
		_shoot(field.get_local_mouse_position())
	if targets.is_empty():
		win()
	field.queue_redraw()


func _random_spawn(radius: float, avoid: Vector2) -> Vector2:
	var pos := Vector2.ZERO
	for attempt in range(20):
		pos = Vector2(
			randf_range(radius, FIELD_SIZE.x - radius),
			randf_range(TOP_MARGIN + radius, FIELD_SIZE.y - radius))
		# Don't spawn on top of the cursor
		if pos.distance_to(avoid) > 160.0:
			break
	return pos


func _move_targets(dt: float) -> void:
	for target in targets:
		target.pos += target.vel * dt
		var r: float = target.radius
		if target.pos.x < r:
			target.pos.x = r
			target.vel.x = absf(target.vel.x)
		elif target.pos.x > FIELD_SIZE.x - r:
			target.pos.x = FIELD_SIZE.x - r
			target.vel.x = -absf(target.vel.x)
		if target.pos.y < TOP_MARGIN + r:
			target.pos.y = TOP_MARGIN + r
			target.vel.y = absf(target.vel.y)
		elif target.pos.y > FIELD_SIZE.y - r:
			target.pos.y = FIELD_SIZE.y - r
			target.vel.y = -absf(target.vel.y)


func _shoot(mouse: Vector2) -> void:
	# Check the targets drawn last first so the one on top is hit
	for i in range(targets.size() - 1, -1, -1):
		if targets[i].pos.distance_to(mouse) <= targets[i].radius:
			var target: Target = targets[i]
			_add_effect(target.pos, target.radius, target.radius * 2.2, 0.3, Color(1, 0.4, 0.3))
			targets.remove_at(i)
			return
	_add_effect(mouse, 4.0, 22.0, 0.2, Color(0.8, 0.8, 0.8))


func _add_effect(pos: Vector2, from_radius: float, to_radius: float, life: float, color: Color) -> void:
	effects.append({"pos": pos, "from": from_radius, "to": to_radius, "life": life, "age": 0.0, "color": color})


func _update_effects(dt: float) -> void:
	for i in range(effects.size() - 1, -1, -1):
		effects[i]["age"] += dt
		if effects[i]["age"] >= effects[i]["life"]:
			effects.remove_at(i)


func _draw_field() -> void:
	var font: Font = ThemeDB.fallback_font
	var mouse: Vector2 = field.get_local_mouse_position()

	for target in targets:
		var r: float = target.radius
		field.draw_circle(target.pos, r, Color(0.85, 0.15, 0.15))
		field.draw_circle(target.pos, r * 0.72, Color.WHITE)
		field.draw_circle(target.pos, r * 0.48, Color(0.85, 0.15, 0.15))
		field.draw_circle(target.pos, r * 0.24, Color.WHITE)

	for effect in effects:
		var t: float = effect["age"] / effect["life"]
		var color: Color = effect["color"]
		color.a = 1.0 - t
		field.draw_arc(effect["pos"], lerpf(effect["from"], effect["to"], t), 0.0, TAU, 48, color, 4.0)

	var reticle_color := Color(1, 1, 0.4)
	field.draw_arc(mouse, 16.0, 0.0, TAU, 32, reticle_color, 2.0)
	field.draw_line(mouse + Vector2(-26, 0), mouse + Vector2(-8, 0), reticle_color, 2.0)
	field.draw_line(mouse + Vector2(8, 0), mouse + Vector2(26, 0), reticle_color, 2.0)
	field.draw_line(mouse + Vector2(0, -26), mouse + Vector2(0, -8), reticle_color, 2.0)
	field.draw_line(mouse + Vector2(0, 8), mouse + Vector2(0, 26), reticle_color, 2.0)

	field.draw_string(font, Vector2(20, FIELD_SIZE.y - 18), "Targets left: %d / %d" % [targets.size(), total_targets],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)

	if has_ended:
		var message: String = "Nice shooting!" if has_won else "Time's up!"
		field.draw_string(font, Vector2(0, FIELD_SIZE.y / 2.0), message,
			HORIZONTAL_ALIGNMENT_CENTER, FIELD_SIZE.x, 64, Color(1, 0.9, 0.3) if has_won else Color(1, 0.4, 0.4))
