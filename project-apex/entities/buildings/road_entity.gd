extends Node3D
# res://entities/buildings/road_entity.gd
# PROJECT APEX: Dynamic Auto-Tiling Road Entity

var my_grid_pos: Vector2i

func _ready() -> void:
	# 1. Figure out exactly where we are on the math grid
	my_grid_pos = GridMath.world_to_grid(global_position)
	
	# 2. Update our own visual state
	update_road_visuals()
	
	# 3. Tell our adjacent neighbors to update their visuals too!
	_update_neighbors()

func update_road_visuals() -> void:
	# Get the bitmask integer (0-15)
	var mask = RoadSystem.calculate_road_mask(my_grid_pos)
	
	# Fetch the correct scene and rotation from our Master Dictionary
	var visual_data = RoadSystem.bitmask_map[mask]
	
	# Clear out the old visual model if one exists
	for child in get_children():
		child.queue_free()
		
	# Instantiate the new 3D model scene from our Dictionary
	var new_visual = visual_data["scene"].instantiate()
	add_child(new_visual)
	
	# Apply the rotation (Convert degrees to radians for Godot 4 3D)
	new_visual.rotation.y = deg_to_rad(visual_data["rot"])

func _update_neighbors() -> void:
	var neighbors = GridMath.get_adjacent_cells(my_grid_pos)
	
	for neighbor_pos in neighbors:
		if RoadSystem._is_road(neighbor_pos):
			# Tell the GameState to trigger an update for our neighbors
			GameState.road_updated.emit(neighbor_pos)
