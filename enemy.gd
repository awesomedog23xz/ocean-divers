extends CharacterBody2D

@export var speed := 200.0            # normal movement speed
@export var jump_force := -400.0      # jump power
@export var swim_speed := 100.0       # slower swim speed
@export var swim_accel := 6.0         # how smooth swimming feels
@export var gravity := 900.0          # gravity on land
@export var water_gravity := 200.0    # weaker gravity in water

@export var player: Node2D

@export var speed = 300

func _physics_process(delta):
	var direction = Vector2()

	if Input.is_action_pressed("ui_right"):
		direction.x += 1
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		direction.y += 1
	if Input.is_action_pressed("ui_up"):
		direction.y -= 1

	velocity = direction.normalized() * speed
	move_and_slide()

var in_water := false
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_axis("ui_left", "ui_right")

	if in_water:
		_apply_swimming(delta, input_dir)
	else:
		_apply_land_movement(delta, input_dir)

	move_and_slide()
	_update_animation()

func _apply_land_movement(delta: float, input_dir: float) -> void:
	velocity.y += gravity * delta
	velocity.x = input_dir * speed

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_force

func _apply_swimming(delta: float, input_dir: float) -> void:
	# Smooth side movement
	var target_x := input_dir * swim_speed
	velocity.x = lerp(velocity.x, target_x, swim_accel * delta)

	# Smooth vertical control
	if Input.is_action_pressed("ui_accept"):
		velocity.y = lerp(velocity.y, -swim_speed, swim_accel * delta)
	else:
		velocity.y = lerp(velocity.y, water_gravity, 0.1)

func _update_animation() -> void:
	if anim == null:
		return

	if in_water:
		anim.play("swim")
	elif !is_on_floor():
		anim.play("jump")
	elif abs(velocity.x) > 10:
		anim.play("run")
	else:
		anim.play("idle")

# --- Connected to WaterArea signals ---
func _on_water_area_body_entered(body: Node) -> void:
	if body == self:
		in_water = true

func _on_water_area_body_exited(body: Node) -> void:
	if body == self:
		in_water = false
