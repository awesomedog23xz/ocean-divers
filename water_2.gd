extends Area2D

## The upward force applied to bodies in the water. Counteracts gravity.
@export var buoyancy_force = 1000.0

## How much the water slows down movement. 0 is no drag, 1 is full stop.
@export var water_drag = 0.05


func _on_body_entered(body):
	# This function is called when a body enters the Area2D.
	# We check if the body has a method called "enter_water".
	# This makes our water area work with any object that can "swim".
	if body.has_method("enter_water"):
		body.enter_water(self) # Pass a reference to this water area.


func _on_body_exited(body):
	# This function is called when a body leaves the Area2D.
	if body.has_method("leave_water"):
		body.leave_water()
