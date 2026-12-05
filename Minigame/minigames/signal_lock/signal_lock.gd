extends Minigame

const SignalLockMonitor = preload("res://minigames/signal_lock/signal_lock_monitor.gd")
const HOLD_TIME := 0.8
const LOSS_FEEDBACK_TIME := 1.25

var _elapsed: float
var _held_time: float
var _phase: float
var _band_width: float
var _drift_rate: float
var _signal_position: float
var _cursor_position: float
var _on_signal: bool

@onready var _monitor: SignalLockMonitor = $Monitor


func start() -> void:
	_elapsed = 0.0
	_held_time = 0.0
	_phase = randf_range(0.0, TAU)

	# Cap the difficulty so the band stays readable and trackable in endless play.
	var intensity := clampf((difficulty - 1.0) / 2.0, 0.0, 1.0)
	_band_width = lerpf(0.19, 0.08, intensity)
	_drift_rate = lerpf(1.25, 2.45, intensity)
	_signal_position = _get_signal_position()
	_cursor_position = _get_cursor_position()
	_on_signal = absf(_cursor_position - _signal_position) <= _band_width / 2.0
	_update_monitor(countdown_time)


func run() -> void:
	if has_ended:
		return

	var delta := get_physics_process_delta_time()
	_elapsed += delta
	_signal_position = _get_signal_position()
	_cursor_position = _get_cursor_position()
	_on_signal = absf(_cursor_position - _signal_position) <= _band_width / 2.0
	_held_time = _held_time + delta if _on_signal else 0.0
	if _held_time >= HOLD_TIME:
		win()
	else:
		_update_monitor(countdown_timer.time_left)


func end() -> void:
	_update_monitor(0.0)


func _on_countdown_timeout() -> void:
	if not has_ended:
		lose()
		countdown_timer.stop()
		# Keep the result visible before the collection deducts a life and moves on.
		await get_tree().create_timer(LOSS_FEEDBACK_TIME, false).timeout

	super()


func _get_signal_position() -> float:
	return 0.5 + 0.32 * sin(_phase + _elapsed * _drift_rate)


func _get_cursor_position() -> float:
	return _monitor.get_cursor_position()


func _update_monitor(seconds_left: float) -> void:
	_monitor.show_round(
		_signal_position, _band_width, _cursor_position, _held_time / HOLD_TIME,
		seconds_left, _on_signal, has_ended, has_won
	)
