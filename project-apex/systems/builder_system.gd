extends Node3D
# res://systems/builder_system.gd

@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var cursor: MeshInstance3D = $BuilderCursor

# Preload both types of entities
const BASE_BUILDING_SCENE = preload("res://entities/buildings/base_building.tscn")
const ROAD_ENTITY_SCENE = preload("res://entities/buildings/road_entity.tscn")

var ground_plane := Plane(Vector3.UP, 0.0)
var current_grid_pos := Vector2i.ZERO

# State Tracking
var current_build_id: String = "road_basic" # Default mode
var is_road_mode: bool = true

func _ready() -> void:
	GameState.building_placed.connect(_on_building_placed)

func _unhandled_input(event: InputEvent) -> void:
	# 1. Update Cursor Position
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		_update_cursor_position(event.position)
		
	# 2. Place Object (Tap/Click)
	if event.is_action_pressed("build_action"):
		_attempt_build()
		
	# 3. Swap Mode (Press TAB or your assigned key)
	if event.is_action_pressed("swap_build_mode"):
		_toggle_build_mode()

func _toggle_build_mode() -> void:
	is_road_mode = !is_road_mode
	current_build_id = "road_basic" if is_road_mode else "base_building"
	print("Builder Mode: ", "ROADS" if is_road_mode else "BUILDINGS")
	_update_cursor_visuals()

func _update_cursor_position(screen_pos: Vector2) -> void:
	var ray_origin = camera.project_ray_origin(screen_pos)
	var ray_normal = camera.project_ray_normal(screen_pos)
	var intersection = ground_plane.intersects_ray(ray_origin, ray_normal)
	
	if intersection != null:
		var new_grid_pos = GridMath.world_to_grid(intersection)
		if new_grid_pos != current_grid_pos:
			current_grid_pos = new_grid_pos
			cursor.global_position = GridMath.grid_to_world(current_grid_pos)
			_update_cursor_visuals()

func _attempt_build() -> void:
	# Logic: Roads can go anywhere empty. Buildings MUST be next to roads.
	var can_place = GridMath.is_cell_buildable(current_grid_pos)
	
	if not is_road_mode and can_place:
		can_place = GridMath.has_adjacent_road(current_grid_pos)
	
	if can_place:
		# Cost: Roads are $50, Buildings are $500
		var cost = 50 if is_road_mode else 500
		GameState.request_build_structure(current_grid_pos, current_build_id, cost)

func _update_cursor_visuals() -> void:
	var mat = cursor.mesh.surface_get_material(0) as StandardMaterial3D
	var buildable = GridMath.is_cell_buildable(current_grid_pos)
	
	# Visual feedback for Road Adjacency (Cities: Skylines style)
	if not is_road_mode and buildable:
		buildable = GridMath.has_adjacent_road(current_grid_pos)
	
	mat.albedo_color = Color(0, 1, 0, 0.5) if buildable else Color(1, 0, 0, 0.5)

func _on_building_placed(grid_pos: Vector2i, build_id: String) -> void:
	var new_node: Node3D
	
	if build_id.begins_with("road"):
		new_node = ROAD_ENTITY_SCENE.instantiate()
	else:
		new_node = BASE_BUILDING_SCENE.instantiate()
		
	add_child(new_node)
	new_node.global_position = GridMath.grid_to_world(grid_pos)
