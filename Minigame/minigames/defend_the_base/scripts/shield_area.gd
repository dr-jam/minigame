extends Area2D

signal projectile_blocked()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	print("Hit")
	if area.is_in_group("arrow"):
		projectile_blocked.emit()
		area.owner.queue_free()
