extends Minigame

class Parcel:
	var due: float
	var printed_right: bool
	var flip: bool
	var resolved := false
	var went_right := false

	func _init(at_gate: float, destination_right: bool, rerouted: bool) -> void:
		due = at_gate
		flip = rerouted
		printed_right = destination_right != rerouted

	func wants_right() -> bool:
		return printed_right != flip


const SORT_SOUND := preload("res://minigames/parcel_sort/click_sort.wav")
const MISTAKE_SOUND := preload("res://minigames/parcel_sort/misroute.wav")

@onready var floor_view: Node2D = $SortingFloor
@onready var sound: AudioStreamPlayer = $Sound

var parcels: Array[Parcel] = []
var elapsed := 0.0
var approach_time := 1.45
var stamp_lead := 0.70
var gate_right := false
var sorted_count := 0
var failed_index := -1
var last_sorted_at := -1.0


func start() -> void:
	countdown_timer.one_shot = true
	gate_right = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var pressure := clampf(difficulty - 1.0, 0.0, 1.0)
	approach_time = lerpf(1.45, 1.10, pressure)
	stamp_lead = approach_time * 0.48
	var total := 5 if pressure >= 0.55 else 4
	var first_due := lerpf(1.70, 1.53, pressure)
	var last_due := lerpf(4.35, 4.47, pressure)

	# Include both a repeated lane and lane changes so a fixed rhythm cannot sort every box.
	var repeat_at := randi_range(1, total - 1)
	var right := randf() < 0.5
	var stamp_slots := range(1, total)
	stamp_slots.shuffle()
	var stamp_count := 2 if pressure >= 0.5 or randf() < 0.35 else 1
	for index in range(total):
		if index != 0 and index != repeat_at:
			right = not right
		var stamped: bool = index == stamp_slots[0] or (stamp_count == 2 and index == stamp_slots[1])
		var time := lerpf(first_due, last_due, float(index) / (total - 1))
		parcels.append(Parcel.new(time + randf_range(-0.05, 0.05), right, stamped))
	floor_view.queue_redraw()


func run() -> void:
	if has_ended:
		if has_won:
			elapsed += get_physics_process_delta_time()
			floor_view.queue_redraw()
		return
	elapsed += get_physics_process_delta_time()
	var parcel := parcels[sorted_count]
	if elapsed >= parcel.due:
		parcel.resolved = true
		parcel.went_right = gate_right
		if gate_right == parcel.wants_right():
			sorted_count += 1
			last_sorted_at = elapsed
			play_cue(SORT_SOUND)
			if sorted_count == parcels.size():
				win()
		else:
			failed_index = sorted_count
			play_cue(MISTAKE_SOUND)
			lose()
	floor_view.queue_redraw()


func _input(event: InputEvent) -> void:
	if has_ended or not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	gate_right = event.pressed and not event.canceled
	floor_view.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not has_ended:
		gate_right = false


func play_cue(cue: AudioStream) -> void:
	if DisplayServer.get_name() != "headless":
		sound.stream = cue
		sound.play()


func end() -> void:
	floor_view.queue_redraw()
