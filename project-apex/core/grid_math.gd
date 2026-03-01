extends Node
# res://core/grid_math.gd
# PROJECT APEX: Mathematical Grid and Snapping System

# The size of one grid cell in 3D meters. 
# 2.0 means one building tile is 2x2 meters in the game world.
const CELL_SIZE: float = 2.0 

# ---------------------------------------------------------
# Core Math Functions (Strictly O(1) Time Complexity)
# ---------------------------------------------------------

## Converts a 3D world position into a 2D grid coordinate (X, Z plane)
func world_to_grid(world_pos: Vector3) -> Vector2i:
	var grid_x = floori(world_pos.x / CELL_SIZE)
	# We use world_pos.z because Y is the vertical axis in Godot 3D
	var grid_z = floori(world_pos.z / CELL_SIZE) 
	
	return Vector2i(grid_x, grid_z)

## Converts a 2D grid coordinate back into a 3D world position.
## Returns the exact center of the cell, making model snapping seamless.
func grid_to_world(grid_pos: Vector2i) -> Vector3:
	var world_x = (float(grid_pos.x) * CELL_SIZE) + (CELL_SIZE / 2.0)
	var world_z = (float(grid_pos.y) * CELL_SIZE) + (CELL_SIZE / 2.0)
	
	# Y is 0.0 assuming the ground is perfectly flat.
	return Vector3(world_x, 0.0, world_z)

## Checks if a specific grid position is free to build on
func is_cell_buildable(grid_pos: Vector2i) -> bool:
	# GameState is our Autoload from Phase 1. 
	# If the dictionary has this key, a building is already there.
	if GameState.city_grid.has(grid_pos):
		return false
	return true
