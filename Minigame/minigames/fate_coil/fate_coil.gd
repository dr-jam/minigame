extends Minigame

const INK := Color("#0c1012")
const GOLD := Color("#e5bd6d")
const MUTED := Color("#917b56")
const ASH := Color("#a7aeb0")
const CENTER := Vector2(640, 367)
const SEALS := [Vector2(556, 363), Vector2(640, 363), Vector2(724, 363)]
const SEAL_RADIUS := 33.0
const REVEAL_TIME := 0.42
const SECOND_CHECK_DIFFICULTY := 1.75

@onready var altar: Control = $Altar
var _rng := RandomNumberGenerator.new()
var _chosen := -1
var _hovered := -1
var _checks_needed := 1
var _checks_passed := 0
var _chance := 0.85
var _reveal_elapsed := 0.0
var _lit := false
var _status := ""


func start() -> void:
	_rng.randomize()
	_chosen = -1
	_hovered = -1
	_checks_passed = 0
	_lit = false
	_reveal_elapsed = 0.0
	_chance = clampf(0.85 - 0.12 * (difficulty - 1.0), 0.42, 0.90)
	_checks_needed = 2 if difficulty >= SECOND_CHECK_DIFFICULTY else 1
	instruction = "Pick a seal! Two fate checks." if _checks_needed == 2 else "Pick a seal!"
	_status = "SURVIVE TWO FATE CHECKS" if _checks_needed == 2 else "PICK A SEAL"
	if not altar.draw.is_connected(_draw_altar):
		altar.draw.connect(_draw_altar)
	altar.queue_redraw()


func run() -> void:
	if has_ended:
		return
	if _chosen == -1:
		_hovered = _seal_at(altar.get_local_mouse_position())
	else:
		_reveal_elapsed += get_physics_process_delta_time()
		# Give a last-second pick its rolls before the framework timer expires.
		if countdown_timer.time_left <= 0.1:
			while not has_ended:
				_reveal()
		elif _reveal_elapsed >= REVEAL_TIME:
			_reveal()
	altar.queue_redraw()


func _input(event: InputEvent) -> void:
	if has_ended or _chosen != -1 or not event.is_action_pressed("primary"):
		return
	if event is InputEventMouseButton:
		_chosen = _seal_at(altar.make_input_local(event).position)
		if _chosen >= 0:
			_status = "THE COIL TURNS"
			altar.queue_redraw()


func _seal_at(point: Vector2) -> int:
	for i in SEALS.size():
		if point.distance_squared_to(SEALS[i]) <= SEAL_RADIUS * SEAL_RADIUS:
			return i
	return -1


func _reveal() -> void:
	_reveal_elapsed = 0.0
	_lit = _rng.randf() < _chance
	if not _lit:
		lose()
		return
	_checks_passed += 1
	if _checks_passed == _checks_needed:
		win()
	else:
		_status = "THE COIL TURNS AGAIN"


func end() -> void:
	if _chosen == -1:
		_status = "TIME RAN OUT"
	elif has_won:
		_status = "FORTUNE FAVORS YOU"
	else:
		_status = "FORTUNE FADES"
	altar.queue_redraw()


func _draw_altar() -> void:
	altar.draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), INK)
	altar.draw_rect(Rect2(36, 34, 1208, 652), Color("#443a2a"), false, 1.0)
	altar.draw_circle(CENTER, 236, Color("#141917"))
	altar.draw_arc(CENTER, 222, 0.0, TAU, 128, Color("#47402e"), 1.0, true)
	altar.draw_arc(CENTER, 206, 0.0, TAU, 128, Color("#2b3028"), 1.0, true)
	for i in 24:
		var direction := Vector2.from_angle(float(i) * TAU / 24.0)
		altar.draw_line(CENTER + direction * 214.0, CENTER + direction * 219.0, MUTED, 1.0, true)
	_draw_serpent()
	_draw_caption("F A T E   C O I L", 129.0, 39, GOLD)
	_draw_caption(_status, 623.0, 24, GOLD if _lit or _chosen == -1 else ASH)
	for i in SEALS.size():
		_draw_seal(i)


func _draw_serpent() -> void:
	var angle := -PI * 0.5
	if _chosen >= 0:
		var turn := clampf(_reveal_elapsed / REVEAL_TIME, 0.0, 1.0)
		angle += TAU * turn
	const RADIUS := 166.0
	var body := PackedVector2Array()
	for i in 91:
		var direction := Vector2.from_angle(angle + 0.10 + float(i) / 90.0 * (TAU - 0.17))
		body.append(CENTER + direction * RADIUS)
	altar.draw_polyline(body, Color("#3f3021"), 19.0, true)
	altar.draw_polyline(body, MUTED, 11.0, true)
	for i in range(5, 87, 5):
		var radial := body[i] - CENTER
		var slash := radial.normalized() * 3.5 + radial.normalized().orthogonal() * 2.0
		altar.draw_line(body[i] - slash, body[i] + slash, Color("#c29f5f"), 1.3, true)
	var head := CENTER + Vector2.from_angle(angle) * RADIUS
	var forward := Vector2.from_angle(angle).orthogonal()
	var flank := forward.orthogonal()
	altar.draw_colored_polygon(PackedVector2Array([
		head + forward * 17.0, head + flank * 11.0,
		head - forward * 13.0, head - flank * 11.0,
	]), GOLD)
	altar.draw_circle(head + forward * 4.0 + flank * 5.0, 2.5, INK)


func _draw_seal(index: int) -> void:
	var point: Vector2 = SEALS[index]
	var selected := index == _chosen
	var revealed := selected and (_checks_passed > 0 or has_ended)
	var tint := MUTED
	if (_chosen == -1 and index == _hovered) or selected:
		tint = GOLD
	if revealed:
		tint = GOLD if _lit else ASH
	altar.draw_circle(point + Vector2(0, 5), SEAL_RADIUS + 2.0, INK)
	altar.draw_circle(point, SEAL_RADIUS, Color("#28271e"))
	altar.draw_arc(point, SEAL_RADIUS, 0.0, TAU, 48, tint, 2.0, true)
	altar.draw_arc(point, SEAL_RADIUS - 6.0, 0.0, TAU, 40, tint, 1.0, true)
	if revealed and not _lit:
		altar.draw_line(point - Vector2(8, 8), point + Vector2(8, 8), tint, 3.0, true)
		altar.draw_line(point + Vector2(-8, 8), point + Vector2(8, -8), tint, 3.0, true)
	else:
		var mark := 14.0 if revealed else 8.0
		altar.draw_colored_polygon(PackedVector2Array([
			point + Vector2(0, -mark), point + Vector2(mark, 0),
			point + Vector2(0, mark), point + Vector2(-mark, 0),
		]), tint)


func _draw_caption(caption: String, y: float, size: int, color: Color) -> void:
	altar.draw_string(ThemeDB.fallback_font, Vector2(0, y), caption,
		HORIZONTAL_ALIGNMENT_CENTER, 1280, size, color)
