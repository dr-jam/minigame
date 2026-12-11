extends Minigame

@export var find_radius: float = 25.0
@export var spawn_area: Rect2 = Rect2(120, 120, 700, 480)

var treasure_scenes: Array[PackedScene] = [
	preload("res://minigames/treasure_hunter/scenes/penny.tscn"),
	preload("res://minigames/treasure_hunter/scenes/paper_clip.tscn"),
	preload("res://minigames/treasure_hunter/scenes/kims_earring.tscn"),
	preload("res://minigames/treasure_hunter/scenes/ring.tscn"),
]
var treasure: Node2D

@onready var detector: TreasurePlayer = $CharacterBody2D
@onready var treasure_container: Node2D = $TreasureContainer


func start() -> void:
	detector.global_position = detector.get_global_mouse_position()

	var treasure_scene: PackedScene = treasure_scenes.pick_random()
	treasure = treasure_scene.instantiate()
	treasure_container.add_child(treasure)
	treasure.position = Vector2(
		randf_range(spawn_area.position.x, spawn_area.end.x),
		randf_range(spawn_area.position.y, spawn_area.end.y)
	)


func run() -> void:
	if has_ended:
		return
	if detector.global_position.distance_to(treasure.global_position) <= find_radius:
		win()


func win() -> void:
	super()
	treasure.z_index = 1


func end() -> void:
	detector.disable_input()
