extends Minigame

const BASE_PROJECTILE_COUNT: int = 3
const BASE_PROJECTILE_WINDOW: float = 3.0
const SPAWN_RANGE: float = 500

@export var base: Node2D
@export var shield_area: Area2D

var projectile: PackedScene = preload("res://minigames/defend_the_base/projectile.tscn")

var projectile_count: int = BASE_PROJECTILE_COUNT
var projectiles_blocked: int = 0

var projectile_interval: float = 1.0

func start() -> void:
	shield_area.projectile_blocked.connect(_on_projectile_block)
	
	instruction = "Block the Arrows!"
	
	projectiles_blocked = 0
	
	projectile_count = BASE_PROJECTILE_COUNT + ceili(difficulty)
	
	projectile_interval = (BASE_PROJECTILE_WINDOW / projectile_count) / difficulty
	
	for i in range(projectile_count):
		_spawn_projectile()
		await get_tree().create_timer(projectile_interval).timeout
		
func _spawn_projectile() -> void:
	var spawn_direction: Vector2 = Vector2.from_angle(randf_range(0, 2*PI))
	var new_projectile = projectile.instantiate()
	new_projectile.position = base.position + (spawn_direction * SPAWN_RANGE)
	new_projectile.base_position = base.position
	new_projectile.look_at(base.position)
	add_child(new_projectile)

func _on_projectile_block() -> void:
	projectiles_blocked += 1
	if projectiles_blocked == projectile_count:
		win()
	
