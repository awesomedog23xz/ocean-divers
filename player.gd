extends CharacterBody2D

@export var speed = 150.0
@export var jump_velocity = -300.0

@export_group("Swimming")
@export var swim_speed = 200.0




# State variables
var is_in_water = false
var current_water_area = null

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _physics_process(delta):
	if is_in_water:
		handle_swimming(delta)
	else:
		handle_walking(delta)

	move_and_slide()

# This is our original ground-based movement code.
func handle_walking(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle Jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

# This is our new water-based movement code.
func handle_swimming(delta):
	# Get input for swimming
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * swim_speed
	
	# Apply Buoyancy
	# This force constantly pushes the player up, overriding gravity
	if current_water_area:
		velocity.y -= current_water_area.buoyancy_force * delta
	
	# Apply Water Drag
	# This slows the player down, creating a feeling of resistance
	if current_water_area:
		velocity = velocity.lerp(Vector2.ZERO, current_water_area.water_drag * delta)


# These functions will be called by the Water Area2D.
func enter_water(water_area):
	is_in_water = true
	current_water_area = water_area
	# You could also add a small splash effect here!

func leave_water():
	is_in_water = false
	current_water_area = null
