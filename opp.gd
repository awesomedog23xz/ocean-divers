extends CharacterBody2D

@export var speed: float = 100.0
@export var left_limit: float = -200.0
@export var right_limit: float = 200.0
@export var min_move_time: float = 1.0
@export var max_move_time: float = 3.0
@export var min_idle_time: float = 0.5
@export var max_idle_time: float = 2.0
@export var killzone_area_path: NodePath

var start_position: Vector2
var moving_right: bool = true
var state := "moving" # "moving" or "idle"
var state_timer: float = 0.0

@onready var killzone_area: Area2D = get_node(killzone_area_path)

func _ready():
	start_position = global_position
	_set_random_timer()
	if killzone_area:
		killzone_area.connect("body_entered", Callable(self, "_on_killzone_body_entered"))

func _set_random_timer():
	if state == "moving":
		state_timer = randf_range(min_move_time, max_move_time)
	else:
		state_timer = randf_range(min_idle_time, max_idle_time)

func _physics_process(delta):
	state_timer -= delta
	if state_timer <= 0:
		if state == "moving":
			state = "idle"
		else:
			state = "moving"
		_set_random_timer()

	if state == "moving":
		var direction = Vector2.ZERO
		if moving_right:
			direction.x = 1
			if global_position.x >= start_position.x + right_limit:
				moving_right = false
		else:
			direction.x = -1
			if global_position.x <= start_position.x + left_limit:
				moving_right = true
		
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

func _on_killzone_body_entered(body):
	# Assuming player has group "player"
	if body.is_in_group("player"):
		queue_free() # Destroy enemy on killzone contact


	
	
