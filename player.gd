extends CharacterBody2D

@export var speed : float = 200.0          # Ground speed
@export var swim_speed : float = 120.0     # Horizontal swim speed
@export var gravity : float = 900.0
@export var water_sinking_gravity : float = 350.0   # How fast player sinks in water
@export var swim_up_strength : float = -200.0       # How strong swim upward is
@export var jump_force : float = -400.0

var in_water : bool = false


func _physics_process(delta: float) -> void:
	var input_dir = Vector2.ZERO
	input_dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")

	if in_water:
		# Horizontal swim movement
		velocity.x = input_dir.x * swim_speed

		# Sinking effect (slow downward fall)
		velocity.y += water_sinking_gravity * delta

		# Swim up when pressing jump
		if Input.is_action_pressed("ui_accept"):
			velocity.y = swim_up_strength

		# Swim down when pressing down
		if Input.is_action_pressed("ui_down"):
			velocity.y += 200 * delta

	else:
		# Normal land movement
		if not is_on_floor():
			velocity.y += gravity * delta

		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = jump_force

		velocity.x = input_dir.x * speed

	move_and_slide()
