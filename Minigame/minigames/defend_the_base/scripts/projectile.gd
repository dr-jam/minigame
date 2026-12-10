extends Node2D

var base_position: Vector2 = Vector2.ZERO
var base_direction: Vector2 = Vector2.ONE

var speed: float = 1.0

func _ready() -> void:
	base_direction = base_position - position



func _physics_process(delta: float) -> void:
	position += base_direction * speed * delta
