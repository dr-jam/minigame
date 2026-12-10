extends Node2D

const TETHER_DISTANCE: float = 50.0

@export var base: Node2D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var mouse_position: Vector2 = get_global_mouse_position() 
	var direction: Vector2 = (mouse_position - base.position).normalized()
	position = base.position + (TETHER_DISTANCE * direction)
	
