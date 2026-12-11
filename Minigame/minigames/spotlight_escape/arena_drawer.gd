extends Node2D

func _draw() -> void:
	var minigame := get_parent()
	if minigame and minigame.has_method("draw_arena"):
		minigame.draw_arena(self)
