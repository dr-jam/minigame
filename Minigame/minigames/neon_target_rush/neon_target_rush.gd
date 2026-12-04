extends Minigame
## Neon Target Rush: click every cyan target; avoid pink decoys.

const SIZE := Vector2(1280, 720)
const CYAN := Color("58f5ed")
const PINK := Color("ff587b")
const INK := Color("0a1422")

@onready var board: Node2D = $Board
@onready var audio: AudioStreamPlayer = $Audio

var hit_sound: AudioStreamWAV
var win_sound: AudioStreamWAV
var miss_sound: AudioStreamWAV
var anchors: Array[Vector2] = []
var positions: Array[Vector2] = []
var decoys: Array[bool] = []
var active: Array[bool] = []
var phases: Array[float] = []
var required: int = 4
var hits: int = 0
var radius: float = 44.0
var elapsed: float = 0.0
var movement: float = 0.0
var speed: float = 1.0
var burst_position := Vector2.ZERO
var burst_age: float = 1.0
var result_text: String = ""


func start() -> void:
	instruction = "Click cyan targets! Avoid X!"
	anchors.clear()
	positions.clear()
	decoys.clear()
	active.clear()
	phases.clear()
	hits = 0
	elapsed = 0.0
	burst_age = 1.0
	result_text = ""
	hit_sound = _make_tone(620.0, 920.0, 0.09)
	win_sound = _make_tone(520.0, 1040.0, 0.25)
	miss_sound = _make_tone(300.0, 110.0, 0.18)
	var level := clampf(difficulty, 1.0, 4.0)
	required = clampi(4 + floori(level - 1.0), 4, 7)
	radius = maxf(26.0, 48.0 - 7.0 * (level - 1.0))
	movement = minf(42.0, 14.0 * (level - 1.0))
	speed = 1.5 + 0.5 * (level - 1.0)
	# Ten separated cells keep every target visible and distinct.
	var cells: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
	cells.shuffle()
	for i in range(required + 2):
		var cell := cells[i]
		var center := Vector2(144.0 + 248.0 * (cell % 5), 245.0 + 245.0 * floori(float(cell) / 5.0))
		anchors.append(center)
		positions.append(center)
		decoys.append(i >= required)
		active.append(true)
		phases.append(randf_range(0.0, TAU))
	if not board.draw.is_connected(_draw_board):
		board.draw.connect(_draw_board)
	board.queue_redraw()


func run() -> void:
	var delta := get_physics_process_delta_time()
	burst_age += delta
	if not has_ended:
		# Hit-test the last displayed positions before advancing them.
		if Input.is_action_just_pressed("primary"):
			_check_click(board.get_local_mouse_position())
		if not has_ended:
			elapsed += delta
			for i in range(positions.size()):
				var angle := elapsed * speed + phases[i]
				positions[i] = anchors[i] + Vector2(sin(angle), cos(angle * 1.13)) * movement
	board.queue_redraw()


func _check_click(point: Vector2) -> void:
	for i in range(positions.size()):
		if not active[i] or point.distance_squared_to(positions[i]) > radius * radius:
			continue
		if decoys[i]:
			result_text = "WRONG TARGET!"
			lose()
			return
		active[i] = false
		hits += 1
		burst_position = positions[i]
		burst_age = 0.0
		if hits >= required:
			win()
		else:
			_play_sound(hit_sound)
		return
	# Empty clicks and previously cleared targets are harmless.


func end() -> void:
	if has_won:
		result_text = "TARGETS CLEARED!"
		_play_sound(win_sound)
	else:
		if result_text.is_empty():
			result_text = "TIME UP!"
		_play_sound(miss_sound)
	board.queue_redraw()


func _make_tone(from_hz: float, to_hz: float, duration: float) -> AudioStreamWAV:
	# Generate short original audio cues without external binary assets.
	var sample_rate := 22050
	var count := roundi(duration * sample_rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var envelope := minf(t * 20.0, 1.0) * (1.0 - t)
		phase += TAU * lerpf(from_hz, to_hz, t) / float(sample_rate)
		data.encode_s16(i * 2, roundi(sin(phase) * envelope * 10000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream


func _play_sound(stream: AudioStream) -> void:
	audio.stream = stream
	audio.play()


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	board.draw_rect(Rect2(Vector2.ZERO, SIZE), INK)
	for x in range(0, 1280, 64):
		board.draw_line(Vector2(x, 0), Vector2(x, 720), Color("172b3c"))
	for y in range(0, 720, 64):
		board.draw_line(Vector2(0, y), Vector2(1280, y), Color("172b3c"))
	board.draw_rect(Rect2(24, 98, 1232, 544), Color("2a4d60"), false, 2.0)
	board.draw_string(font, Vector2(34, 64), "NEON TARGET RUSH", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, CYAN)
	board.draw_string(font, Vector2(850, 64), "%d / %d CLEARED" % [hits, required], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
	for i in range(required):
		board.draw_rect(Rect2(850 + i * 44, 77, 36, 6), CYAN if i < hits else Color("284052"))
	for i in range(positions.size()):
		if active[i]:
			_draw_target(positions[i], decoys[i])
	if burst_age < 0.28:
		var fade := 1.0 - burst_age / 0.28
		for i in range(8):
			var direction := Vector2.from_angle(i * TAU / 8.0)
			var p := burst_position + direction * (radius + burst_age * 140.0)
			board.draw_circle(p, 4.0 * fade, Color(CYAN, fade))
	board.draw_string(font, Vector2(32, 681), "CLICK CYAN RINGS   /   AVOID PINK X   /   EMPTY CLICKS ARE SAFE", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("b0c7d5"))
	if has_ended:
		board.draw_rect(Rect2(305, 296, 670, 128), Color(INK, 0.96))
		var color := CYAN if has_won else PINK
		board.draw_rect(Rect2(305, 296, 670, 128), color, false, 3.0)
		board.draw_string(font, Vector2(305, 374), result_text, HORIZONTAL_ALIGNMENT_CENTER, 670, 38, color)


func _draw_target(p: Vector2, is_decoy: bool) -> void:
	var color := PINK if is_decoy else CYAN
	board.draw_circle(p, radius + 7.0, Color(color, 0.12), true, -1.0, true)
	board.draw_circle(p, radius, Color("182c40"), true, -1.0, true)
	board.draw_arc(p, radius - 2.0, 0.0, TAU, 64, color, 3.0, true)
	if is_decoy:
		var d := radius * 0.43
		board.draw_line(p - Vector2(d, d), p + Vector2(d, d), color, 5.0, true)
		board.draw_line(p + Vector2(-d, d), p + Vector2(d, -d), color, 5.0, true)
	else:
		board.draw_arc(p, radius * 0.55, 0.0, TAU, 48, color, 2.0, true)
		board.draw_circle(p, radius * 0.14, color, true, -1.0, true)
