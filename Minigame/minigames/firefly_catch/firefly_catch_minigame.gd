extends Minigame
## Firefly Catch: click the glowing fireflies before time runs out.
## Clicking a moth loses the game. Higher difficulty means more fireflies
## to catch, faster bugs, and more moths.

const FIREFLY_RADIUS: float = 14.0
const MOTH_RADIUS: float = 18.0
const CLICK_RADIUS: float = 42.0
const MARGIN: float = 60.0

var fireflies: Array[Dictionary] = []
var moths: Array[Dictionary] = []
var bursts: Array[Dictionary] = []
var stars: Array[Vector2] = []
var caught: int = 0
var needed: int = 3
var speed: float = 160.0
var time_passed: float = 0.0
var lose_flash: float = 0.0

@onready var canvas: Node2D = $Canvas
@onready var counter_label: Label = $CounterLabel


func start() -> void:
	instruction = "Catch the fireflies!"
	fireflies.clear()
	moths.clear()
	bursts.clear()
	stars.clear()
	caught = 0
	time_passed = 0.0
	lose_flash = 0.0

	var d: float = maxf(difficulty, 1.0)
	needed = clampi(3 + roundi(1.5 * (d - 1.0)), 3, 8)
	speed = minf(160.0 * pow(d, 0.6), 420.0)
	var moth_count: int = clampi(roundi(1.5 * d) - 1, 1, 5)

	var size: Vector2 = _screen_size()
	for i in range(40):
		stars.append(Vector2(randf() * size.x, randf() * size.y * 0.6))
	# A couple of extra fireflies so the last one isn't a frustrating chase.
	for i in range(needed + 1):
		fireflies.append(_make_bug(size))
	for i in range(moth_count):
		moths.append(_make_bug(size))

	canvas.draw.connect(_on_canvas_draw)
	_update_label()


func run() -> void:
	var delta: float = get_physics_process_delta_time()
	time_passed += delta
	var size: Vector2 = _screen_size()

	for bug in fireflies:
		_move_bug(bug, delta, size)
	for bug in moths:
		_move_bug(bug, delta, size)
	for burst in bursts:
		burst.t += delta
	bursts = bursts.filter(func(b): return b.t < 0.4)
	lose_flash = maxf(lose_flash - delta, 0.0)

	if not has_ended and Input.is_action_just_pressed("primary"):
		_handle_click(canvas.get_local_mouse_position())

	canvas.queue_redraw()


func end() -> void:
	if has_won:
		counter_label.text = "Jar full!"
	else:
		counter_label.text = "Oops!"


func _handle_click(pos: Vector2) -> void:
	# Moths take priority so careless clicks near one are punished.
	for bug in moths:
		if pos.distance_to(bug.pos) <= MOTH_RADIUS + 10.0:
			lose_flash = 0.5
			bursts.append({"pos": bug.pos, "t": 0.0, "color": Color(1, 0.3, 0.3)})
			lose()
			return

	var best: int = -1
	var best_dist: float = CLICK_RADIUS
	for i in range(fireflies.size()):
		var dist: float = pos.distance_to(fireflies[i].pos)
		if dist <= best_dist:
			best_dist = dist
			best = i
	if best == -1:
		return

	bursts.append({"pos": fireflies[best].pos, "t": 0.0, "color": Color(1, 1, 0.5)})
	fireflies.remove_at(best)
	caught += 1
	_update_label()
	if caught >= needed:
		win()


func _make_bug(size: Vector2) -> Dictionary:
	var angle: float = randf() * TAU
	return {
		"pos": Vector2(randf_range(MARGIN, size.x - MARGIN), randf_range(MARGIN + 60.0, size.y - MARGIN)),
		"vel": Vector2.from_angle(angle) * speed * randf_range(0.7, 1.1),
		"phase": randf() * TAU,
	}


func _move_bug(bug: Dictionary, delta: float, size: Vector2) -> void:
	# Wander: gently rotate the velocity so the flight looks organic.
	var turn: float = sin(time_passed * 2.5 + bug.phase) * 2.0 * delta
	bug.vel = bug.vel.rotated(turn)
	bug.pos += bug.vel * delta
	if bug.pos.x < MARGIN or bug.pos.x > size.x - MARGIN:
		bug.vel.x = -bug.vel.x
		bug.pos.x = clampf(bug.pos.x, MARGIN, size.x - MARGIN)
	if bug.pos.y < MARGIN + 40.0 or bug.pos.y > size.y - MARGIN:
		bug.vel.y = -bug.vel.y
		bug.pos.y = clampf(bug.pos.y, MARGIN + 40.0, size.y - MARGIN)


func _update_label() -> void:
	counter_label.text = "%d / %d" % [caught, needed]


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size


func _on_canvas_draw() -> void:
	var size: Vector2 = _screen_size()
	# Night sky and grass.
	canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.05, 0.14))
	for i in range(stars.size()):
		var twinkle: float = 0.5 + 0.5 * sin(time_passed * 3.0 + i)
		canvas.draw_circle(stars[i], 1.5, Color(1, 1, 1, 0.3 + 0.5 * twinkle))
	canvas.draw_circle(Vector2(size.x - 140, 110), 50, Color(0.95, 0.93, 0.8))
	canvas.draw_circle(Vector2(size.x - 122, 98), 46, Color(0.04, 0.05, 0.14))
	canvas.draw_rect(Rect2(0, size.y - 70, size.x, 70), Color(0.05, 0.16, 0.08))

	# Moths: dusty grey wings that flap.
	for bug in moths:
		var flap: float = 0.6 + 0.4 * absf(sin(time_passed * 14.0 + bug.phase))
		var p: Vector2 = bug.pos
		var wing := PackedVector2Array([
			p, p + Vector2(-MOTH_RADIUS * 1.4 * flap, -MOTH_RADIUS), p + Vector2(-MOTH_RADIUS * 1.2 * flap, MOTH_RADIUS * 0.8)])
		canvas.draw_colored_polygon(wing, Color(0.55, 0.5, 0.45))
		wing = PackedVector2Array([
			p, p + Vector2(MOTH_RADIUS * 1.4 * flap, -MOTH_RADIUS), p + Vector2(MOTH_RADIUS * 1.2 * flap, MOTH_RADIUS * 0.8)])
		canvas.draw_colored_polygon(wing, Color(0.55, 0.5, 0.45))
		canvas.draw_circle(p, 6, Color(0.3, 0.27, 0.24))

	# Fireflies: pulsing glow around a bright core.
	for bug in fireflies:
		var pulse: float = 0.6 + 0.4 * sin(time_passed * 6.0 + bug.phase)
		canvas.draw_circle(bug.pos, FIREFLY_RADIUS * 2.6, Color(1, 0.95, 0.3, 0.12 * pulse))
		canvas.draw_circle(bug.pos, FIREFLY_RADIUS * 1.6, Color(1, 0.95, 0.3, 0.25 * pulse))
		canvas.draw_circle(bug.pos, FIREFLY_RADIUS * 0.7, Color(1, 1, 0.7))

	# Catch / miss bursts.
	for burst in bursts:
		var k: float = burst.t / 0.4
		var c: Color = burst.color
		c.a = 1.0 - k
		canvas.draw_arc(burst.pos, 10.0 + 50.0 * k, 0, TAU, 24, c, 4.0)

	if lose_flash > 0.0:
		canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0, 0, lose_flash * 0.4))
