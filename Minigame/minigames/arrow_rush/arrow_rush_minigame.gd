extends Minigame

# The order of these textures matches the button direction IDs.
const ARROWS: Array[Texture2D] = [
	preload("res://minigames/arrow_rush/up.svg"),
	preload("res://minigames/arrow_rush/down.svg"),
	preload("res://minigames/arrow_rush/left.svg"),
	preload("res://minigames/arrow_rush/right.svg")
]
const HIT_SOUND: AudioStream = preload("res://minigames/arrow_rush/hit.wav")
const WIN_SOUND: AudioStream = preload("res://minigames/arrow_rush/win.wav")
const MISS_SOUND: AudioStream = preload("res://minigames/arrow_rush/miss.wav")

const READY_COLOR := Color("#b7bfea")
const ACTIVE_COLOR := Color("#ffda76")
const CORRECT_COLOR := Color("#67efb5")
const WRONG_COLOR := Color("#ff7188")
const BASE_LENGTH: int = 4
const MAX_LENGTH: int = 8
const BASE_TIME: float = 5.5
const MIN_TIME: float = 3.6

var sequence: Array[int] = []
var next_index: int = 0
var wrong_input: bool = false
var cards: Array[Panel] = []
var card_arrows: Array[TextureRect] = []

@onready var sequence_row: HBoxContainer = $Board/SequenceRow
@onready var status: Label = $Board/Status
@onready var progress_label: Label = $Board/Progress
@onready var time_label: Label = $Board/TimeLeft
@onready var buttons: Array[Button] = [$Board/Up, $Board/Down, $Board/Left, $Board/Right]
@onready var audio: AudioStreamPlayer = $Feedback

func start() -> void:
	instruction = "Match the arrows!"
	skip_time = 0.85
	var level: float = maxf(difficulty, 1.0)
	var length: int = clampi(roundi(BASE_LENGTH * sqrt(level)), BASE_LENGTH, MAX_LENGTH)
	countdown_time = clampf(BASE_TIME / sqrt(level), MIN_TIME, BASE_TIME)

	sequence.clear()
	next_index = 0
	wrong_input = false
	cards.clear()
	card_arrows.clear()
	for child in sequence_row.get_children():
		sequence_row.remove_child(child)
		child.queue_free()
	for i in range(length):
		var direction: int = randi_range(0, 3)
		sequence.append(direction)
		_add_card(direction)

	for i in range(buttons.size()):
		buttons[i].disabled = false
		var callback: Callable = _on_direction_pressed.bind(i)
		if not buttons[i].pressed.is_connected(callback):
			buttons[i].pressed.connect(callback)

	status.text = "Click the arrows in order!"
	status.modulate = Color.WHITE
	time_label.text = "%.1f s" % countdown_time
	time_label.modulate = Color.WHITE
	_update_cards()

func run() -> void:
	if has_ended:
		return
	time_label.text = "%.1f s" % countdown_timer.time_left
	time_label.modulate = WRONG_COLOR if countdown_timer.time_left <= 1.5 else Color.WHITE

func _on_direction_pressed(direction: int) -> void:
	if has_ended:
		return
	if direction != sequence[next_index]:
		wrong_input = true
		lose()
		return

	next_index += 1
	_update_cards()
	if next_index == sequence.size():
		win()
	else:
		_play_sound(HIT_SOUND)

func end() -> void:
	for button in buttons:
		button.disabled = true
	if has_won:
		status.text = "SEQUENCE COMPLETE!"
		status.modulate = CORRECT_COLOR
		_play_sound(WIN_SOUND)
	else:
		status.text = "WRONG DIRECTION!" if wrong_input else "TIME'S UP!"
		status.modulate = WRONG_COLOR
		time_label.modulate = WRONG_COLOR
		_play_sound(MISS_SOUND)
	_update_cards()

func _add_card(direction: int) -> void:
	var card := Panel.new()
	card.custom_minimum_size = Vector2(104, 104)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sequence_row.add_child(card)
	cards.append(card)

	var arrow := TextureRect.new()
	arrow.texture = ARROWS[direction]
	arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow.position = Vector2(23, 23)
	arrow.size = Vector2(58, 58)
	card.add_child(arrow)
	card_arrows.append(arrow)

func _update_cards() -> void:
	progress_label.text = "%d / %d" % [next_index, sequence.size()]
	for i in range(cards.size()):
		var tint: Color = READY_COLOR
		var background := Color("#34395e")
		var border: Color = Color("#515782")
		if i < next_index:
			tint = CORRECT_COLOR
			background = Color("#214d49")
			border = CORRECT_COLOR
		elif i == next_index:
			if has_ended and not has_won:
				tint = WRONG_COLOR
				background = Color("#572e48")
				border = WRONG_COLOR
			else:
				tint = ACTIVE_COLOR
				background = Color("#51452e")
				border = ACTIVE_COLOR
		cards[i].add_theme_stylebox_override("panel", _card_style(background, border))
		card_arrows[i].modulate = tint

func _card_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	return style

func _play_sound(stream: AudioStream) -> void:
	audio.stream = stream
	audio.play()
