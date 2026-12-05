extends Minigame

const RACER_SCENE: PackedScene = preload("res://minigames/drag_racer/racer.tscn")
const FINISH_LINE_SCENE: PackedScene = preload("res://minigames/drag_racer/finish_line.tscn")

const SPEED: float = 250.0 # units per second
const TURN_RATE: float = 4.0
const START_DELAY: float = 0.75
const TIME_MARGIN: float = 1.3

var racer: Node2D
var delay_left: float
var last_offset: float
var lap_distance: float

@onready var race_track: Path2D = $RaceTrack
@onready var track_line: Line2D = $RaceTrack/Line2D


func start() -> void:
	instruction = "Race!"
	delay_left = START_DELAY
	lap_distance = 0.0
	last_offset = 0.0
	
	# set countdown time with knowledge of racer speed
	var lap_time := race_track.curve.get_baked_length() / (SPEED * difficulty)
	countdown_time = START_DELAY + lap_time * TIME_MARGIN
	
	# draw race track
	var points := race_track.curve.get_baked_points()
	points.remove_at(points.size() - 1)
	track_line.points = points
	
	# draw finish line
	var finish_line: Node2D = FINISH_LINE_SCENE.instantiate()
	var begin := race_track.curve.sample_baked_with_rotation(0.0)
	finish_line.position = begin.origin
	finish_line.rotation = begin.x.angle()
	race_track.add_child(finish_line)
	
	# draw racer
	racer = RACER_SCENE.instantiate()
	add_child(racer)
	racer.position = begin.origin
	racer.rotation = begin.x.angle()


func run() -> void:
	if has_ended:
		return
	
	# delay start
	if delay_left > 0.0:
		delay_left -= get_physics_process_delta_time()
		return
	
	# racer driving and turning speed increases with difficulty
	var step := get_physics_process_delta_time() * difficulty
	if Input.is_action_pressed("primary"):
		# turn on left-click
		racer.rotation -= TURN_RATE * step
	racer.position += Vector2.from_angle(racer.rotation) * SPEED * step
	
	if _is_off_road():
		lose()
		return
	
	_update_lap()
	if lap_distance >= race_track.curve.get_baked_length():
		win()


func _is_off_road() -> bool:
	var pos := race_track.to_local(racer.position)
	var nearest := race_track.curve.get_closest_point(pos)
	return pos.distance_to(nearest) > track_line.width / 2.0


func _update_lap() -> void:
	# total length of the curve
	var length := race_track.curve.get_baked_length()
	# offset along the curve to the nearest point
	var offset := race_track.curve.get_closest_offset(race_track.to_local(racer.position))
	# get delta offset from last frame
	lap_distance += wrapf(offset - last_offset, -length / 2.0, length / 2.0)
	last_offset = offset


func end() -> void:
	pass
