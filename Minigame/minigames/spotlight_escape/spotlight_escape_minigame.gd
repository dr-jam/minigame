extends Minigame

const ARENA_SIZE := Vector2(1280.0, 720.0)
const PLAYER_RADIUS := 14.0
const EXIT_RADIUS := 34.0

var player_pos: Vector2 = Vector2(140.0, 360.0)
var player_trail: PackedVector2Array = PackedVector2Array()
var exit_pos: Vector2 = Vector2(1140.0, 360.0)

var dash_cooldown: float = 0.0
var dash_timer: float = 0.0

var spotlights: Array[Dictionary] = []
var flash_alpha: float = 0.0
var caught_pos: Vector2 = Vector2.ZERO

@onready var arena: Node2D = $Arena


func start() -> void:
	instruction = "Get to the Exit!"
	skip_time = 1.2

	# diff scaling
	var diff: float = maxf(1.0, difficulty)
	var scale_t: float = 1.0 - exp(-(diff - 1.0) * 0.65)

	# time diff scaling
	countdown_time = lerpf(6.5, 3.8, scale_t)

	# clear lane so minigame is possible
	var safe_lane_y: float = randf_range(260.0, 460.0)
	player_pos = Vector2(120.0, clampf(safe_lane_y + randf_range(-60.0, 60.0), 180.0, 540.0))
	exit_pos = Vector2(1150.0, clampf(safe_lane_y + randf_range(-60.0, 60.0), 180.0, 540.0))
	player_trail.clear()
	dash_cooldown = 0.0
	dash_timer = 0.0
	flash_alpha = 0.0

	# more lights diff scaling
	var count: int = clampi(2 + int(floor((diff - 1.0) * 1.4)), 2, 5)

	# reduce light stacking
	var x_start: float = 340.0
	var x_end: float = 960.0

	# bigger lights and speed diff scaling 
	var cone_arc_deg: float = lerpf(9.5, 16.5, scale_t)
	var base_length: float = lerpf(320.0, 430.0, scale_t)
	var sweep_deg: float = lerpf(24.0, 38.0, scale_t)
	var sweep_speed: float = lerpf(1.35, 2.35, scale_t)

	spotlights.clear()
	var base_phase: float = randf() * TAU
	for i in range(count):
		var frac: float = float(i + 1) / float(count + 1)
		var origin_x: float = lerpf(x_start, x_end, frac)
		var from_top: bool = (i % 2 == 0)
		var origin_y: float = 36.0 if from_top else 684.0
		var base_ang: float = PI * 0.5 if from_top else -PI * 0.5
		
		# give space to pass
		var dist_to_safe_lane: float = absf(safe_lane_y - origin_y)
		var max_fair_length: float = maxf(290.0, dist_to_safe_lane + 75.0)
		var beam_length: float = minf(base_length, max_fair_length)

		spotlights.append({
			"origin": Vector2(origin_x, origin_y),
			"base_angle": base_ang,
			"angle": base_ang,
			"sweep_range": deg_to_rad(sweep_deg),
			"speed": sweep_speed * (1.0 if i % 2 == 0 else -1.0),
			"arc": deg_to_rad(cone_arc_deg),
			"length": beam_length,
			"phase": base_phase + float(i) * (PI * 0.75),
		})

	arena.queue_redraw()


func run() -> void:
	var dt: float = get_physics_process_delta_time()

	if flash_alpha > 0.0:
		flash_alpha = maxf(0.0, flash_alpha - dt * 2.5)

	var time_sec: float = Time.get_ticks_msec() / 1000.0
	for s in spotlights:
		s["angle"] = s["base_angle"] + sin(time_sec * s["speed"] + s["phase"]) * s["sweep_range"]

	if has_ended:
		arena.queue_redraw()
		return

	if dash_cooldown > 0.0:
		dash_cooldown = maxf(0.0, dash_cooldown - dt)
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - dt)

	if Input.is_action_just_pressed("primary") and dash_cooldown <= 0.0:
		dash_timer = 0.16
		dash_cooldown = 0.9

	var target: Vector2 = arena.get_local_mouse_position()
	target.x = clampf(target.x, 40.0, ARENA_SIZE.x - 40.0)
	target.y = clampf(target.y, 40.0, ARENA_SIZE.y - 40.0)

	var move_speed: float = 540.0 if dash_timer <= 0.0 else 1150.0
	var to_target: Vector2 = target - player_pos
	var dist: float = to_target.length()
	if dist > 1.0:
		var step: float = minf(dist, move_speed * dt)
		player_pos += (to_target / dist) * step

	player_trail.append(player_pos)
	if player_trail.size() > 10:
		player_trail.remove_at(0)

	if player_pos.distance_to(exit_pos) <= PLAYER_RADIUS + EXIT_RADIUS:
		flash_alpha = 0.7
		win()
		arena.queue_redraw()
		return

	for s in spotlights:
		if _is_point_in_cone(player_pos, s["origin"], s["angle"], s["arc"], s["length"]):
			caught_pos = player_pos
			flash_alpha = 0.9
			lose()
			arena.queue_redraw()
			return

	arena.queue_redraw()


func _is_point_in_cone(pt: Vector2, origin: Vector2, dir_angle: float, half_arc: float, max_len: float) -> bool:
	var offset: Vector2 = pt - origin
	var d: float = offset.length()
	if d > max_len - PLAYER_RADIUS * 0.4:
		return false
	if d < 12.0:
		return true
	var ang_diff: float = absf(wrapf(offset.angle() - dir_angle, -PI, PI))
	return ang_diff <= half_arc

# got ai to help create arena as well as debugging and finding optimal numbers for diff scaling
func draw_arena(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), Color(0.06, 0.07, 0.11, 1.0), true)

	var grid_color := Color(0.11, 0.13, 0.19, 1.0)
	for x in range(0, 1281, 80):
		canvas.draw_line(Vector2(x, 0), Vector2(x, 720), grid_color, 1.0)
	for y in range(0, 721, 80):
		canvas.draw_line(Vector2(0, y), Vector2(1280, y), grid_color, 1.0)

	canvas.draw_rect(Rect2(Vector2(16, 16), ARENA_SIZE - Vector2(32, 32)), Color(0.22, 0.25, 0.34, 1.0), false, 6.0)

	var pulse: float = 0.85 + 0.15 * sin(Time.get_ticks_msec() / 140.0)
	canvas.draw_circle(exit_pos, EXIT_RADIUS * 1.45 * pulse, Color(0.15, 0.95, 0.55, 0.18))
	canvas.draw_circle(exit_pos, EXIT_RADIUS, Color(0.15, 0.95, 0.55, 0.45))
	canvas.draw_arc(exit_pos, EXIT_RADIUS, 0.0, TAU, 32, Color(0.35, 1.0, 0.68, 1.0), 3.0)

	for s in spotlights:
		var orig: Vector2 = s["origin"]
		var ang: float = s["angle"]
		var half_arc: float = s["arc"]
		var length: float = s["length"]

		var pts := PackedVector2Array()
		pts.append(orig)
		var segments: int = 16
		for j in range(segments + 1):
			var a: float = lerpf(ang - half_arc, ang + half_arc, float(j) / float(segments))
			pts.append(orig + Vector2.from_angle(a) * length)

		var cone_color := Color(1.0, 0.22, 0.25, 0.38) if (has_ended and not has_won) else Color(1.0, 0.93, 0.45, 0.28)
		var edge_color := Color(1.0, 0.3, 0.3, 0.85) if (has_ended and not has_won) else Color(1.0, 0.96, 0.65, 0.65)
		canvas.draw_colored_polygon(pts, cone_color)
		canvas.draw_line(orig, pts[1], edge_color, 2.0)
		canvas.draw_line(orig, pts[pts.size() - 1], edge_color, 2.0)

		canvas.draw_circle(orig, 14.0, Color(0.25, 0.28, 0.35, 1.0))
		canvas.draw_circle(orig, 7.0, edge_color)

	for idx in range(player_trail.size()):
		var ratio: float = float(idx + 1) / float(player_trail.size())
		canvas.draw_circle(player_trail[idx], PLAYER_RADIUS * 0.75 * ratio, Color(0.35, 0.75, 1.0, 0.22 * ratio))

	var body_color := Color(0.3, 0.82, 1.0, 1.0) if dash_timer <= 0.0 else Color(0.75, 0.96, 1.0, 1.0)
	canvas.draw_circle(player_pos, PLAYER_RADIUS, body_color)
	canvas.draw_arc(player_pos, PLAYER_RADIUS, 0.0, TAU, 24, Color.WHITE, 2.0)

	var look_dir: Vector2 = (arena.get_local_mouse_position() - player_pos).limit_length(4.0)
	canvas.draw_rect(Rect2(player_pos + look_dir + Vector2(-9, -5), Vector2(18, 6)), Color(0.08, 0.09, 0.14, 1.0), true)
	canvas.draw_circle(player_pos + look_dir + Vector2(-4, -2), 2.0, Color.WHITE)
	canvas.draw_circle(player_pos + look_dir + Vector2(4, -2), 2.0, Color.WHITE)

	if flash_alpha > 0.0:
		var flash_col := Color(0.2, 1.0, 0.55, flash_alpha * 0.35) if has_won else Color(1.0, 0.15, 0.2, flash_alpha * 0.45)
		canvas.draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), flash_col, true)
		if not has_won and has_ended:
			canvas.draw_arc(caught_pos, 32.0, 0.0, TAU, 24, Color(1.0, 0.25, 0.25, 1.0), 4.0)
