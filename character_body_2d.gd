extends CharacterBody2D

@export var move_speed: float = 200.0
@export var jump_force: float = 400.0
@export var gravity: float = 900.0
@export var swim_speed: float = 120.0
@export var swim_up_force: float = 200.0

var sprite: Node = null
var in_water: bool = false

func _ready() -> void:
	# Find a sprite automatically
	sprite = get_node_or_null("AnimatedSprite2D")
	if sprite == null:
		sprite = get_node_or_null("Sprite2D")
	if sprite == null:
		print("Warning: No sprite found in player!")

	# Connect to all water areas in the scene
	var water_areas: Array = get_tree().get_nodes_in_group("WaterAreas")
	for water_area in water_areas:
		if not water_area.is_connected("body_entered", Callable(self, "_on_water_area_body_entered")):
			water_area.body_entered.connect(_on_water_area_body_entered)
		if not water_area.is_connected("body_exited", Callable(self, "_on_water_area_body_exited")):
			water_area.body_exited.connect(_on_water_area_body_exited)

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_axis("ui_left", "ui_right")
	
	if in_water:
		_swim_motion(input_dir)
	else:
		_land_motion(input_dir, delta)
	
	_flip_sprite(input_dir)
	move_and_slide()

# --- Land movement ---
func _land_motion(input_dir: float, delta: float) -> void:
	velocity.x = input_dir * move_speed

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = -jump_force

	# Animation
	if sprite != null:
		if is_on_floor():
			if abs(velocity.x) > 10:
				_play_sprite("run")
			else:
				_play_sprite("idle")
		else:
			_play_sprite("jump")

# --- Swimming movement ---
func _swim_motion(input_dir: float) -> void:
	velocity.x = input_dir * swim_speed

	if Input.is_action_pressed("ui_up"):
		velocity.y = -swim_up_force
	elif Input.is_action_pressed("ui_down"):
		velocity.y = swim_up_force
	else:
		velocity.y *= 0.9  # gentle drag in water

	if sprite != null:
		_play_sprite("swim")

# --- Sprite helpers ---
func _play_sprite(anim_name: String) -> void:
	if sprite is AnimatedSprite2D:
		if sprite.animation != anim_name:
			sprite.play(anim_name)
	elif sprite is Sprite2D:
		# Optional: handle static sprite
		pass

func _flip_sprite(input_dir: float) -> void:
	if sprite == null:
		return
	
	if input_dir > 0:
		sprite.scale.x = 1
	elif input_dir < 0:
		sprite.scale.x = -1

# --- Water signals ---
func _on_water_area_body_entered(_body: Node) -> void:
	if _body == self:
		in_water = true

func _on_water_area_body_exited(_body: Node) -> void:
	if _body == self:
		in_water = false
