extends Node2D

@export var width: float = 1200.0
@export var surface_y: float = 400.0
@export var resolution: int = 80
@export var amplitude: float = 12.0
@export var speed: float = 2.0
@export var wavelength: float = 120.0
@export var damping: float = 0.98
@export var depth: float = 3000.0
@export var color: Color = Color(0.2, 0.5, 1.0, 0.7)

var poly: Polygon2D
var area: Area2D
var base_points: Array = []
var velocities: Array = []
var heights: Array = []
var time: float = 0.0

func _ready() -> void:
	
	if not has_node("WaterPoly"):
		poly = Polygon2D.new()
		poly.name = "WaterPoly"
		add_child(poly)
	else:
		poly = $WaterPoly

	poly.color = color

	if not has_node("WaterArea"):
		area = Area2D.new()
		area.name = "WaterArea"
		add_child(area)
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		shape.shape = rect
		area.add_child(shape)
	else:
		area = $WaterArea
		# ensure it has a CollisionShape2D
		if not area.has_node("CollisionShape2D"):
			var shape2 := CollisionShape2D.new()
			var rect2 := RectangleShape2D.new()
			shape2.shape = rect2
			area.add_child(shape2)

	# Connect signals safely (no duplicate)
	if not area.is_connected("body_entered", Callable(self, "_on_body_entered")):
		area.body_entered.connect(_on_body_entered)
	if not area.is_connected("body_exited", Callable(self, "_on_body_exited")):
		area.body_exited.connect(_on_body_exited)

	
	resolution = max(4, resolution)
	base_points.resize(resolution + 1)
	velocities.resize(resolution + 1)
	heights.resize(resolution + 1)

	var step: float = width / float(resolution)
	for i in range(resolution + 1):
		var x: float = i * step
		base_points[i] = Vector2(x, surface_y)
		velocities[i] = 0.0
		heights[i] = 0.0

	_update_polygon()
	_resize_collision()
	set_process(true)

func _process(delta: float) -> void:
	time += delta
	_step_waves(delta)
	_update_polygon()

func _step_waves(delta: float) -> void:
	if base_points.size() == 0:
		return
	for i in range(resolution + 1):
		var left: float = heights[i - 1] if i > 0 else 0.0
		var right: float = heights[i + 1] if i < resolution else 0.0
		var force: float = -heights[i] * 5.0 + (left + right - 2.0 * heights[i]) * 1.2
		var world_x: float = base_points[i].x
		var ambient: float = sin((world_x / wavelength) * TAU + time * speed) * (amplitude * 0.25)
		velocities[i] += (force + ambient * 0.2) * delta
		velocities[i] *= pow(damping, delta * 60.0)
	for i in range(resolution + 1):
		heights[i] += velocities[i] * delta * 60.0

func _update_polygon() -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i in range(resolution + 1):
		var p: Vector2 = base_points[i] + Vector2(0, heights[i])
		pts.append(p)
	for i in range(resolution, -1, -1):
		var p: Vector2 = base_points[i] + Vector2(0, depth)
		pts.append(p)
	
	poly.polygon = pts

func _resize_collision() -> void:
	var shape: CollisionShape2D = area.get_node_or_null("CollisionShape2D")
	if not shape or not shape.shape:
		return
	var rect_shape: RectangleShape2D = shape.shape
	rect_shape.size = Vector2(width, depth)
	shape.position = Vector2(width / 2.0, surface_y + depth / 2.0)

func splash_at(global_x: float, force: float = 200.0) -> void:
	if base_points.size() == 0:
		return
	var local_x: float = to_local(Vector2(global_x, 0)).x
	var nearest: int = int(clamp(round(local_x / (width / resolution)), 0, resolution))
	var radius: int = 3
	for i in range(max(0, nearest - radius), min(resolution, nearest + radius) + 1):
		var dist: int = abs(i - nearest)
		var applied: float = force / (1.0 + dist * 1.5)
		velocities[i] += applied


func _on_body_entered(_body: Node) -> void:
	print("Body entered water at ", _body.global_position)

func _on_body_exited(_body: Node) -> void:
	print("Body exited water")
