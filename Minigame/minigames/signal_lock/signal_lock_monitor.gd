extends Control

const DESKTOP := Color("#008080")
const WINDOW := Color("#c0c0c0")
const WINDOW_EDGE := Color("#202020")
const NAVY := Color("#000080")
const INSET := Color("#ececec")
const INSET_EDGE := Color("#737373")
const GRID := Color("#dddddd")
const TEXT := Color("#262626")
const SIGNAL := Color("#00645f")
const SIGNAL_FILL := Color("#d9eeeb")
const SIGNAL_ACTIVE_FILL := Color("#bde3da")
const TIMEOUT := Color("#8e241e")
const TRACK_LEFT := 184.0
const TRACK_RIGHT := 1096.0
const TRACK_TOP := 223.0
const TRACK_BOTTOM := 428.0

var _signal_position := 0.5
var _band_width := 0.19
var _cursor_position := 0.5
var _progress := 0.0
var _seconds_left := 5.0
var _on_signal := false
var _finished := false
var _won := false

@onready var _font := get_theme_default_font()


func get_cursor_position() -> float:
	return clampf(inverse_lerp(TRACK_LEFT, TRACK_RIGHT, get_local_mouse_position().x), 0.0, 1.0)


func show_round(
	signal_position: float, band_width: float, cursor_position: float, progress: float,
	seconds_left: float, on_signal: bool, finished: bool, won: bool
) -> void:
	_signal_position = signal_position
	_band_width = band_width
	_cursor_position = cursor_position
	_progress = clampf(progress, 0.0, 1.0)
	_seconds_left = seconds_left
	_on_signal = on_signal
	_finished = finished
	_won = won
	queue_redraw()


func _draw() -> void:
	if not _font:
		return

	draw_rect(Rect2(Vector2.ZERO, size), DESKTOP)
	draw_rect(Rect2(88, 47, 1120, 592), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(80, 39, 1120, 592), WINDOW)
	draw_rect(Rect2(81, 40, 1118, 590), WINDOW_EDGE, false, 2.0)
	draw_rect(Rect2(82, 41, 1116, 2), Color.WHITE)
	draw_rect(Rect2(82, 43, 2, 586), Color.WHITE)
	draw_rect(Rect2(86, 45, 1108, 34), NAVY)
	draw_string(_font, Vector2(98, 68), "Signal Lock", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	draw_string(
		_font, Vector2(105, 112), "Move the mouse left or right. Stay in the band for 0.8 s.",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TEXT
	)

	# The collection's countdown is drawn in front of this taskbar.
	var taskbar_top := size.y - 64.0
	draw_rect(Rect2(0, taskbar_top, size.x, 64), WINDOW)
	draw_rect(Rect2(0, taskbar_top, size.x, 2), WINDOW_EDGE)
	draw_rect(Rect2(2, taskbar_top + 2, size.x - 4.0, 2), Color.WHITE)
	_draw_timer()
	_draw_track()
	_draw_lock_meter()
	if _finished and not _won:
		_draw_loss_dialog()


func _draw_timer() -> void:
	_draw_inset(Rect2(990, 89, 185, 37), INSET)
	draw_string(
		_font, Vector2(1001, 112), "Time left", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TEXT
	)
	var time_display := "—" if _won else "%.1f s" % _seconds_left
	var timer_color := TIMEOUT if _seconds_left <= 1.0 and not _won else NAVY
	draw_string(
		_font, Vector2(1082, 114), time_display, HORIZONTAL_ALIGNMENT_RIGHT, 82, 20, timer_color
	)


func _draw_track() -> void:
	_draw_inset(Rect2(105, 143, 1070, 352), Color.WHITE)
	draw_rect(Rect2(125, 164, 16, 12), SIGNAL_FILL)
	draw_rect(Rect2(125, 164, 16, 12), SIGNAL, false)
	draw_string(
		_font, Vector2(150, 176), "Signal band", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TEXT
	)

	for tick in range(25):
		var x := _track_x(tick / 24.0)
		var tick_height := 11.0 if tick % 4 == 0 else 5.0
		draw_line(Vector2(x, TRACK_TOP), Vector2(x, TRACK_BOTTOM), GRID)
		draw_line(Vector2(x, TRACK_BOTTOM), Vector2(x, TRACK_BOTTOM + tick_height), INSET_EDGE)
	for row in range(5):
		var y := lerpf(TRACK_TOP, TRACK_BOTTOM, row / 4.0)
		draw_line(Vector2(TRACK_LEFT, y), Vector2(TRACK_RIGHT, y), GRID)

	var left := _track_x(_signal_position - _band_width / 2.0)
	var right := _track_x(_signal_position + _band_width / 2.0)
	var band := Rect2(left, TRACK_TOP, right - left, TRACK_BOTTOM - TRACK_TOP)
	draw_rect(band, SIGNAL_ACTIVE_FILL if _on_signal else SIGNAL_FILL)
	draw_rect(band, SIGNAL, false, 2.0)

	var wave := PackedVector2Array()
	for point in range(49):
		var step := point / 48.0
		var envelope := sin(step * PI)
		var amplitude := sin(step * TAU * 3.0) * envelope * 37.0
		wave.append(Vector2(lerpf(left, right, step), band.get_center().y + amplitude))
	draw_polyline(wave, SIGNAL, 2.0, true)

	var cursor_x := _track_x(_cursor_position)
	var cursor_top := Vector2(cursor_x, TRACK_TOP - 8)
	var cursor_bottom := Vector2(cursor_x, TRACK_BOTTOM + 9)
	draw_line(cursor_top, cursor_bottom, Color.WHITE, 6.0, true)
	draw_line(cursor_top, cursor_bottom, NAVY, 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		cursor_bottom,
		cursor_bottom + Vector2(-7, 11),
		cursor_bottom + Vector2(7, 11)
	]), NAVY)
	draw_string(
		_font, Vector2(cursor_x - 30, 469), "You", HORIZONTAL_ALIGNMENT_CENTER, 60, 14, NAVY
	)


func _draw_lock_meter() -> void:
	var status := "Find the signal band"
	var status_color := TEXT
	if _finished:
		status = "Signal locked" if _won else "Lock incomplete"
		status_color = SIGNAL if _won else TIMEOUT
	elif _on_signal:
		status = "Locking signal..."
		status_color = SIGNAL

	draw_string(
		_font, Vector2(105, 526), "Lock progress", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TEXT
	)
	var meter := Rect2(105, 538, 1070, 27)
	_draw_inset(meter, INSET)
	var fill := meter.grow(-4.0)
	var filled_width := fill.size.x * _progress
	for offset in range(0, ceili(filled_width), 21):
		draw_rect(
			Rect2(fill.position + Vector2(offset, 0), Vector2(minf(filled_width - offset, 18.0), fill.size.y)),
			NAVY
		)

	_draw_inset(Rect2(105, 581, 1070, 32), INSET)
	draw_string(_font, Vector2(115, 602), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, status_color)


func _draw_loss_dialog() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.32))
	var dialog := Rect2(442, 277, 396, 166)
	draw_rect(Rect2(dialog.position + Vector2(7, 7), dialog.size), Color(0, 0, 0, 0.3))
	draw_rect(dialog, WINDOW)
	draw_rect(dialog.grow(-1.0), WINDOW_EDGE, false, 2.0)
	draw_rect(Rect2(444, 279, 392, 2), Color.WHITE)
	draw_rect(Rect2(448, 283, 384, 32), NAVY)
	draw_string(
		_font, Vector2(458, 305), "Round result", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE
	)

	var warning_sign := PackedVector2Array([
		Vector2(480, 393), Vector2(501, 351), Vector2(522, 393)
	])
	draw_colored_polygon(warning_sign, Color("#ffe087"))
	warning_sign.append(warning_sign[0])
	draw_polyline(warning_sign, WINDOW_EDGE, 2.0, true)
	draw_rect(Rect2(499, 366, 4, 13), WINDOW_EDGE)
	draw_rect(Rect2(499, 383, 4, 4), WINDOW_EDGE)

	draw_string(_font, Vector2(543, 373), "Time's up!", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, TEXT)
	draw_string(_font, Vector2(544, 402), "You lost a life.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TEXT)


func _draw_inset(rect: Rect2, fill: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect.grow(-1.0), INSET_EDGE, false, 2.0)
	draw_rect(Rect2(rect.position.x + 2.0, rect.end.y - 2.0, rect.size.x - 4.0, 2), Color.WHITE)
	draw_rect(Rect2(rect.end.x - 2.0, rect.position.y + 2.0, 2, rect.size.y - 4.0), Color.WHITE)


func _track_x(position: float) -> float:
	return lerpf(TRACK_LEFT, TRACK_RIGHT, position)
