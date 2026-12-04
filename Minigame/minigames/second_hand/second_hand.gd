extends Minigame

static var CENTER : Vector2
static var TPS : int


static var _isready : bool = false
static var tick : int = 0
static var ticks_since_click : int = 0

static var total_error : int = 0
# is in ms
static var seconds : int = 0
static var dead : bool = true

static var threshhold : int


const BASE_TARGET : int = 5
static var target : int
func start() -> void:
	target = BASE_TARGET + floor(5*(difficulty-1))
	instruction = "click every second for "+str(target)+" seconds lol"
	countdown_time = target + 2
	skip_time = 1
	
	CENTER = get_viewport().get_visible_rect().size/2
	%center.global_position = CENTER
	
	TPS = 60
	#	just going to assume this tbh
	
	reset()
	_isready = true
	

func win():
	%congration.visible = true
	%congration.offset = Vector2(randf_range(-200, 200), randf_range(-200, 200))
	
	has_won = true
#	???
	super()

	
func run() -> void:
	#win()
	#print(target)
	#assert(false)
	if has_ended:
		%congration.offset = Vector2(randf_range(-200, 200), randf_range(-200, 200))
		# lol
		return

	var clicked = Input.is_action_just_pressed("primary") or Input.is_action_just_pressed("secondary")
	
	if !_isready or dead:
		if clicked:
			reset()
			dead = false
		return

	if clicked:
		seconds += 1
		var error = 1000.0/TPS * ticks_since_click - 1000
		total_error += abs(error)
		ticks_since_click = 0
		
		%second_hand.rotate(deg_to_rad(6))
		%minute_hand.rotate(deg_to_rad(0.1))
		%hour_hand.rotate(deg_to_rad(0.1/60))
		%seconds_data.text = str(seconds)
		%err_data.text = str(total_error)
		
		if error > 0:
			# late
			%relerr_data.text = "+" + str(floor(abs(error))) + "ms"
			if error >= 50:
				%relerr_data.label_settings.font_color = Color.ORANGE_RED
		elif error < 0:
			# early
			%relerr_data.text = "-" + str(floor(abs(error))) + "ms"
			if error <= -50:
				%relerr_data.label_settings.font_color = Color.ROYAL_BLUE
		else:
			%relerr_data.text = "+-0ms"
			%relerr_data.label_settings.font_color = Color.WHITE_SMOKE

		
		if seconds >= target:
			win()
			has_ended = true
			# smh godot node system laggy ahh
			return
		
		if total_error > 1000 :
			%err_data.label_settings.font_color = Color.RED
			dead = true
			lose()
			has_ended = true

	
	ticks_since_click += 1
	tick += 1
	


func reset():
	tick = 0
	ticks_since_click = 0
	total_error = 0
	seconds = 0
	dead = true
	
	
	%second_hand.rotation_degrees = -90
	%minute_hand.rotation_degrees = -90
	%hour_hand.rotation_degrees = -90
	%seconds_data.text = str(0)
	%err_data.text = str(0)
	%err_data.label_settings.font_color = Color.BLACK

	
	%relerr_data.text = "+-0ms"
	%relerr_data.label_settings.font_color = Color.WHITE_SMOKE
