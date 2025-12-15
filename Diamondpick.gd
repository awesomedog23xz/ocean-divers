extends CollisionShape2D

@export var value:int = 1

func _on_area_2d_body_entered(_body: Node2D) -> void:
	print(value)
	queue_free()
