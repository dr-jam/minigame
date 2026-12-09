extends Minigame

const BAR_WIDTH: float = 800.0
const BAR_HEIGHT: float = 60.0
const BAR_CENTER: Vector2 = Vector2(640.0, 360.0)
const NEEDLE_OVERHANG: float = 24.0

const BASE_SPEED: float = 650.0
const BASE_ZONE_WIDTH: float = 150.0
const MIN_ZONE_WIDTH: float = 40.0
const MAX_SPEED: float = MIN_ZONE_WIDTH * 0.5 * 60.0

const COLOR_BG := Color("#1b1f2e")
const COLOR_BAR := Color("#3a4060")
const COLOR_BAR_EDGE := Color("#9aa3c7")
const COLOR_ZONE := Color("#3ddc84")
const COLOR_NEEDLE := Color("#ffffff")
const COLOR_FAIL := Color("#ff4d4d")

var needle_x: float = 0.0
var needle_dir: float = 1.0
var needle_speed: float = BASE_SPEED
var zone_start: float = 0.0
var zone_width: float = BASE_ZONE_WIDTH
var flash_time: float = 0.0

@onready var board: Node2D = $Board


func start() -> void:
	instruction = "Click"
	flash_time = 0.0

	var d: float = maxf(difficulty, 0.5)
	needle_speed = minf(BASE_SPEED * sqrt(d), MAX_SPEED)
	zone_width = maxf(BASE_ZONE_WIDTH / sqrt(d), MIN_ZONE_WIDTH)
	zone_start = randf_range(BAR_WIDTH * 0.15, BAR_WIDTH * 0.85 - zone_width)
	needle_x = 0.0
	needle_dir = 1.0

	board.draw.connect(_draw_board)
	board.queue_redraw()


func run() -> void:
	var delta: float = get_physics_process_delta_time()
	board.queue_redraw()
	if has_ended:
		flash_time += delta
		return

	needle_x += needle_dir * needle_speed * delta
	if needle_x >= BAR_WIDTH:
		needle_x = BAR_WIDTH - (needle_x - BAR_WIDTH)
		needle_dir = -1.0
	elif needle_x <= 0.0:
		needle_x = -needle_x
		needle_dir = 1.0

	if Input.is_action_just_pressed("primary"):
		if is_needle_in_zone():
			win()
		else:
			lose()


func is_needle_in_zone() -> bool:
	return needle_x >= zone_start and needle_x <= zone_start + zone_width


func _draw_board() -> void:
	var bar_rect := Rect2(BAR_CENTER - Vector2(BAR_WIDTH, BAR_HEIGHT) * 0.5, Vector2(BAR_WIDTH, BAR_HEIGHT))

	board.draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), COLOR_BG)

	var bar_color: Color = COLOR_BAR
	if has_ended and not has_won:
		bar_color = COLOR_BAR.lerp(COLOR_FAIL, 0.6)
	board.draw_rect(bar_rect, bar_color)

	var zone_color: Color = COLOR_ZONE
	if has_won:
		zone_color = COLOR_ZONE.lerp(Color.WHITE, 0.5 + 0.5 * sin(flash_time * 20.0))
	board.draw_rect(Rect2(bar_rect.position + Vector2(zone_start, 0.0), Vector2(zone_width, BAR_HEIGHT)), zone_color)

	board.draw_rect(bar_rect, COLOR_BAR_EDGE, false, 4.0)

	var x: float = bar_rect.position.x + needle_x
	var top := Vector2(x, bar_rect.position.y - NEEDLE_OVERHANG)
	var bottom := Vector2(x, bar_rect.end.y + NEEDLE_OVERHANG)
	var needle_color: Color = COLOR_NEEDLE
	if has_ended:
		needle_color = COLOR_ZONE if has_won else COLOR_FAIL
	board.draw_line(top, bottom, needle_color, 6.0, true)
	board.draw_colored_polygon(PackedVector2Array([top + Vector2(-12.0, -14.0), top + Vector2(12.0, -14.0), top]), needle_color)
