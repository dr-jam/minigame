extends Minigame

const INK := Color("#10282c")
const SHELL := Color("#284447")
const RIM := Color("#69817a")
const GLASS := Color("#b7cfac")
const GRID := Color("#94b59c")
const BAND := Color("#285f55")
const AMBER := Color("#ffad56")
const PAPER := Color("#f6efd6")
const TRACK := Rect2(205, 273, 870, 154)

@onready var face: Control = $Face

var phase := 0.0
var needle := 0.0
var target := 0.5
var band_width := 0.18
var sweep_speed := 0.56
var clicked := false


func start() -> void:
	var scale_factor := sqrt(clampf(difficulty, 1.0, 4.0))
	band_width = 0.18 / scale_factor
	sweep_speed = 0.56 * scale_factor
	target = randf_range(0.30, 0.70)
	phase = 0.0
	needle = 0.0
	clicked = false
	if not face.draw.is_connected(_draw_face):
		face.draw.connect(_draw_face)
	face.queue_redraw()


func run() -> void:
	if has_ended:
		return
	phase = fposmod(phase + sweep_speed * get_physics_process_delta_time(), 2.0)
	needle = pingpong(phase, 1.0)
	face.queue_redraw()


func _input(event: InputEvent) -> void:
	if has_ended or not event.is_action_pressed("primary"):
		return
	clicked = true
	if absf(needle - target) <= band_width * 0.5:
		win()
	else:
		lose()


func end() -> void:
	face.queue_redraw()


func _draw_face() -> void:
	face.draw_rect(Rect2(Vector2.ZERO, face.size), INK)
	var zoom := minf(face.size.x / 1280.0, face.size.y / 720.0)
	var offset := (face.size - Vector2(1280, 720) * zoom) * 0.5
	face.draw_set_transform(offset, 0.0, Vector2.ONE * zoom)

	# Receiver chassis and recessed glass.
	face.draw_rect(Rect2(138, 151, 1004, 434), Color("#0b1d20"))
	face.draw_rect(Rect2(138, 143, 1004, 434), SHELL)
	face.draw_rect(Rect2(138, 143, 1004, 434), RIM, false, 2.0)
	for x in [155, 1125]:
		for y in [160, 560]:
			face.draw_circle(Vector2(x, y), 4.5, RIM)
			face.draw_line(Vector2(x - 2, y + 2), Vector2(x + 2, y - 2), INK, 1.5)
	_text(Vector2(188, 209), "SIGNAL LOCK", 34, PAPER)
	face.draw_rect(Rect2(188, 235, 904, 232), INK)
	face.draw_rect(Rect2(194, 241, 892, 220), GLASS)
	for i in range(21):
		var x := TRACK.position.x + TRACK.size.x * i / 20.0
		face.draw_line(Vector2(x, 253), Vector2(x, 442), GRID)
		var tick := 9 if i % 5 == 0 else 4
		face.draw_line(Vector2(x, 443), Vector2(x, 443 + tick), INK, 2.0)
	for i in range(5):
		var y := TRACK.position.y + TRACK.size.y * i / 4.0
		face.draw_line(Vector2(205, y), Vector2(1075, y), GRID)

	# The dark band, brackets, and radio pulse mark the same capture interval.
	var center := TRACK.position.x + TRACK.size.x * target
	var width := TRACK.size.x * band_width
	face.draw_rect(Rect2(center - width / 2, TRACK.position.y, width, TRACK.size.y), BAND)
	var pulse := PackedVector2Array()
	for i in range(241):
		var u := i / 240.0
		var distance := (u - target) / band_width
		var amplitude := 3.0 + 46.0 * exp(-6.0 * distance * distance)
		pulse.append(Vector2(TRACK.position.x + TRACK.size.x * u,
				TRACK.get_center().y + sin(distance * 36.0) * amplitude))
	face.draw_polyline(pulse, RIM, 2.0, true)
	for edge in [center - width / 2, center + width / 2]:
		face.draw_rect(Rect2(edge - 2, 265, 4, 170), INK)
	var cursor_x := TRACK.position.x + TRACK.size.x * needle
	face.draw_line(Vector2(cursor_x, 264), Vector2(cursor_x, 434), INK, 8.0)
	face.draw_line(Vector2(cursor_x, 264), Vector2(cursor_x, 434), AMBER, 4.0)
	face.draw_colored_polygon(PackedVector2Array([Vector2(cursor_x - 8, 253),
			Vector2(cursor_x + 8, 253), Vector2(cursor_x, 265)]), INK)

	var message := "Click when the needle is inside the dark band"
	var lamp := AMBER
	if has_ended:
		if has_won:
			message = "Signal locked"
			lamp = GLASS
		elif clicked:
			message = "Missed the signal"
		else:
			message = "Signal timed out"
	face.draw_circle(Vector2(205, 519), 11.0, INK)
	face.draw_circle(Vector2(205, 519), 6.0, lamp)
	_text(Vector2(233, 528), message, 25, PAPER)


func _text(at: Vector2, value: String, font_size: int, color: Color) -> void:
	face.draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT,
			-1, font_size, color)
