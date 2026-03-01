extends Node3D
# res://systems/camera_controller.gd
# PROJECT APEX: Event-Driven Mobile Camera Rig

@export var pan_speed: float = 0.05
@export var zoom_speed: float = 1.0
@export var min_zoom: float = 5.0
@export var max_zoom: float = 25.0

@onready var camera: Camera3D = $Camera3D

# Mobile touch tracking
var touch_points: Dictionary = {}
var start_zoom_distance: float = 0.0
var start_camera_y: float = 0.0

func _unhandled_input(event: InputEvent) -> void:
	# ---------------------------------------------------------
	# 1. MOBILE TOUCH & PINCH-TO-ZOOM LOGIC
	# ---------------------------------------------------------
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
		else:
			touch_points.erase(event.index)
			
		# If exactly 2 fingers are touching, calculate the starting distance for pinch
		if touch_points.size() == 2:
			var points = touch_points.values()
			start_zoom_distance = points[0].distance_to(points[1])
			start_camera_y = camera.position.y
			
	elif event is InputEventScreenDrag:
		touch_points[event.index] = event.position
		
		# 1-Finger Swipe: Pan the Camera Rig
		if touch_points.size() == 1:
			# Notice we invert the drag so the camera moves opposite to the swipe
			var pan_vector = Vector3(-event.relative.x, 0, -event.relative.y) * pan_speed
			position += pan_vector
			
		# 2-Finger Pinch: Zoom the Camera
		elif touch_points.size() == 2:
			var points = touch_points.values()
			var current_distance = points[0].distance_to(points[1])
			
			# Avoid dividing by zero
			if current_distance > 0:
				var zoom_factor = start_zoom_distance / current_distance
				var new_y = clamp(start_camera_y * zoom_factor, min_zoom, max_zoom)
				
				# Move camera closer/further on its local axes
				camera.position.y = new_y
				camera.position.z = new_y # Keep the 45-degree angle consistent

	# ---------------------------------------------------------
	# 2. PC FALLBACK (For testing in the editor)
	# ---------------------------------------------------------
	# Use Right-Click or Middle-Click drag to pan on PC
	if event is InputEventMouseMotion and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)):
		var pan_vector = Vector3(-event.relative.x, 0, -event.relative.y) * pan_speed
		position += pan_vector
		
	# Use Scroll Wheel to zoom on PC
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.position.y = clamp(camera.position.y - zoom_speed, min_zoom, max_zoom)
			camera.position.z = clamp(camera.position.z - zoom_speed, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.position.y = clamp(camera.position.y + zoom_speed, min_zoom, max_zoom)
			camera.position.z = clamp(camera.position.z + zoom_speed, min_zoom, max_zoom)
