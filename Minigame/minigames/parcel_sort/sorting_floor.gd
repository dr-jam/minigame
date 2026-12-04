extends Node2D

const FLOOR := Color("#30494a")
const GROOVE := Color("#2a3e40")
const IRON := Color("#182b2d")
const RAIL := Color("#819591")
const BELT := Color("#455a59")
const SEAM := Color("#5b6e69")
const INK := Color("#25302c")
const PAPER := Color("#fff3d5")
const KRAFT := Color("#d79959")
const TAPE := Color("#e5b976")
const ORANGE := Color("#ffad53")
const RED := Color("#af302b")
const GOOD := Color("#9ba96f")
const GATE := Vector2(640, 441)
const ENTRY_Y := -62.0
const EXIT_TIME := 0.42
const OUTPUTS := [Vector2(271, 584), Vector2(1009, 584)]

@onready var game = get_parent()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), FLOOR)
	for x in range(-720, 1280, 65):
		draw_line(Vector2(x, 0), Vector2(x+720, 720), GROOVE, 1.0)
	_draw_belts()
	_draw_sorting_notes()
	_draw_counter()
	_draw_scanner()
	_draw_switch()
	for i in range(game.parcels.size() - 1, -1, -1):
		_draw_parcel(i)
	_draw_outcome()

func _draw_belts() -> void:
	for side in range(2):
		var dest: Vector2 = OUTPUTS[side]
		var normal := (dest - GATE).normalized()
		var across := Vector2(-normal.y, normal.x)
		draw_line(GATE, dest, IRON, 110.0, true)
		draw_line(GATE, dest, RAIL, 99.0, true)
		draw_line(GATE, dest, BELT, 87.0, true)
		var offset := fmod(float(game.elapsed) * 210.0, 36.0)
		for j in range(0, 11):
			var p := GATE + normal * (offset + j * 36.0)
			draw_line(p - across * 40.0, p + across * 40.0, SEAM, 3.0, true)
	_draw_chute(false)
	_draw_chute(true)
	draw_rect(Rect2(532, -5, 216, GATE.y + 15), IRON)
	draw_rect(Rect2(538, -5, 204, GATE.y + 6), RAIL)
	draw_rect(Rect2(546, -5, 188, GATE.y + 4), BELT)
	var flow_speed := (GATE.y - ENTRY_Y) / float(game.approach_time)
	var belt_offset := fmod(float(game.elapsed) * flow_speed, 35.0)
	for j in range(-1, 14):
		var y := belt_offset + 35.0 * j
		if y < GATE.y:
			draw_line(Vector2(548,y), Vector2(732,y), SEAM, 2.0)
	for y in range(19, 436, 53):
		draw_circle(Vector2(542,y), 2.0, IRON)
		draw_circle(Vector2(738,y), 2.0, IRON)

func _draw_chute(right: bool) -> void:
	var center: Vector2 = OUTPUTS[1 if right else 0]
	var active: bool = game.gate_right == right
	var r := Rect2(center - Vector2(105,7), Vector2(210,60))
	draw_rect(r.grow(4), IRON)
	draw_rect(r, ORANGE if active else RAIL)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 7)), PAPER if active else SEAM)
	_text(Vector2(r.position.x, r.position.y + 35), "RIGHT" if right else "LEFT", 24, INK, r.size.x)
	_text(Vector2(r.position.x, r.position.y + 53), "HOLD" if right else "RELEASE", 15, INK, r.size.x)

func _draw_sorting_notes() -> void:
	draw_rect(Rect2(47,63,310,255), IRON)
	draw_rect(Rect2(40,55,310,255), PAPER)
	draw_rect(Rect2(40,55,8,255), KRAFT)
	_text(Vector2(68,118), "PARCEL", 45, INK)
	_text(Vector2(68,165), "SWITCH", 45, INK)
	draw_line(Vector2(70,185), Vector2(317,185), KRAFT, 2.0)
	_text(Vector2(70,222), "Follow the arrow.", 24, INK)
	draw_rect(Rect2(70,245,66,34), RED)
	_text(Vector2(70,270), "FLIP", 20, PAPER, 66)
	_text(Vector2(148,270), "Reverse it.", 23, INK)

func _draw_counter() -> void:
	var r := Rect2(944,67,280,99)
	draw_rect(r.grow(4), IRON)
	draw_rect(r, PAPER)
	_text(Vector2(962,103), "Sorted", 23, INK)
	_text(Vector2(1058,104), "%d / %d" % [game.sorted_count,game.parcels.size()], 25, INK, 143)
	var step := 242.0 / maxi(1,game.parcels.size())
	for i in range(game.parcels.size()):
		var tint := GOOD if i < game.sorted_count else Color("#d4c4a5")
		draw_rect(Rect2(964.0 + step * i, 124, step - 6.0, 17.0), tint)

func _draw_scanner() -> void:
	var y: float = lerpf(GATE.y, ENTRY_Y, game.stamp_lead / game.approach_time)
	var fresh := false
	for parcel in game.parcels:
		var since_stamp: float = game.elapsed - (parcel.due - game.stamp_lead)
		if parcel.flip and since_stamp >= 0.0 and since_stamp < 0.12:
			fresh = true
	draw_line(Vector2(537,y), Vector2(747,y), Color("#c8b889"), 2.0)
	for x in [512.0, 742.0]:
		draw_rect(Rect2(x-4,y-22,34,44), IRON)
		draw_rect(Rect2(x,y-18,26,36), KRAFT)
		draw_line(Vector2(x+4,y+10),Vector2(x+21,y-7), INK, 4.0, true)
		draw_circle(Vector2(x+12,y-11), 3.0, PAPER if fresh else INK)
	if fresh:
		draw_rect(Rect2(536,y-17,12,34), ORANGE)
		draw_rect(Rect2(732,y-17,12,34), ORANGE)

func _draw_switch() -> void:
	var toward := Vector2(1,0.42) if game.gate_right else Vector2(-1,0.42)
	var base := GATE + Vector2(0,55)
	var tip := base + toward * 64.0
	draw_circle(base, 18.0, IRON, true, -1.0, true)
	draw_line(base, tip, IRON, 19.0, true)
	draw_line(base, tip, ORANGE, 10.0, true)
	draw_circle(base, 6.0, PAPER, true, -1.0, true)
	draw_line(Vector2(550,GATE.y), Vector2(730,GATE.y), ORANGE, 6.0)

func _draw_parcel(index: int) -> void:
	var parcel = game.parcels[index]
	var time_left: float = parcel.due - game.elapsed
	if time_left > game.approach_time:
		return
	var position_on_belt: Vector2 = Vector2(GATE.x, lerpf(GATE.y, ENTRY_Y, time_left/game.approach_time))
	var failed: bool = game.failed_index == index
	if failed:
		position_on_belt = GATE
	elif parcel.resolved:
		var t := clampf(-time_left / EXIT_TIME, 0.0, 1.0)
		if t >= 1.0:
			return
		position_on_belt = GATE.lerp(OUTPUTS[1 if parcel.went_right else 0], t)
	var flipped: bool = parcel.flip and time_left <= game.stamp_lead
	_draw_carton(position_on_belt, parcel.printed_right, flipped, failed)

func _draw_carton(pos: Vector2, right: bool, flip: bool, failed: bool) -> void:
	draw_set_transform(pos)
	var carton := Rect2(-78,-39,156,78)
	draw_rect(Rect2(-76,-33,158,82), IRON)
	draw_rect(carton.grow(2), RED if failed else IRON)
	draw_rect(carton,KRAFT)
	draw_rect(Rect2(-78,28,156,11), Color("#b77944"))
	draw_line(Vector2(-77,-37),Vector2(77,-37),TAPE,3.0)
	draw_rect(Rect2(-4,-38,17,66), TAPE)
	draw_rect(Rect2(-67,-28,61,49), PAPER)
	var direction := 1.0 if right else -1.0
	var arrow := PackedVector2Array()
	for point in [Vector2(-20,-5), Vector2(0,-5), Vector2(0,-15), Vector2(20,0), Vector2(0,15),Vector2(0,5),Vector2(-20,5)]:
		arrow.append(Vector2(-36 + point.x*direction, -3 + point.y))
	draw_colored_polygon(arrow,INK)
	if flip:
		draw_set_transform(pos+Vector2(36,-1), -0.07)
		draw_rect(Rect2(-35,-20,70,40), RED)
		draw_rect(Rect2(-31,-16,62,32), PAPER, false, 1.5)
		_text(Vector2(-34,8), "FLIP", 21, PAPER, 68)
	else:
		for n in range(12):
			draw_rect(Rect2(23+n*3,8,1 if n%3 else 2,9), Color("#916340"))
	draw_set_transform(Vector2.ZERO)

func _draw_outcome() -> void:
	if not game.has_ended:
		return
	var box := Rect2(902,208,336,130)
	draw_rect(box.grow(4), IRON)
	draw_rect(box, PAPER)
	draw_rect(Rect2(box.position, Vector2(8,box.size.y)), GOOD if game.has_won else RED)
	if game.has_won:
		_text(Vector2(925,262), "All sorted!", 34, INK)
		return
	if game.failed_index < 0:
		_text(Vector2(925,262), "Time’s up!", 32, INK)
		return
	var parcel = game.parcels[game.failed_index]
	var needed_right: bool = parcel.printed_right != parcel.flip
	_text(Vector2(924,252), "Wrong belt!", 31, RED)
	var expected := "RIGHT" if needed_right else "LEFT"
	var actual := "RIGHT" if parcel.went_right else "LEFT"
	_text(Vector2(925,286), ("FLIP meant " if parcel.flip else "Arrow meant ") + expected + ".", 21, INK)
	_text(Vector2(925,314), "Sent " + actual + ".", 21, INK)

func _text(pos: Vector2, value: String, size: int, color: Color, width := -1.0) -> void:
	var alignment := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(ThemeDB.fallback_font,pos,value,alignment,width,size,color)
