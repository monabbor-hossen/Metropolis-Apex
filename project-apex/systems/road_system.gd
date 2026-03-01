extends Node
# res://systems/road_system.gd

# CRITICAL: If "road_straight.tscn" is spelled differently or in a different folder, 
# you MUST change these paths below or the Autoload will crash!
var scene_straight = preload("res://assets/road_straight.tscn")
var scene_corner = preload("res://assets/road_straight.tscn")
var scene_t_junction = preload("res://assets/road_straight.tscn")
var scene_cross = preload("res://assets/road_straight.tscn")
var scene_dead_end = preload("res://assets/road_straight.tscn")

var bitmask_map: Dictionary = {
	0: {"scene": scene_dead_end, "rot": 0},
	1: {"scene": scene_dead_end, "rot": 0},
	2: {"scene": scene_dead_end, "rot": -90},
	4: {"scene": scene_dead_end, "rot": 180},
	8: {"scene": scene_dead_end, "rot": 90},
	5: {"scene": scene_straight, "rot": 0},
	10: {"scene": scene_straight, "rot": 90},
	3: {"scene": scene_corner, "rot": 0},
	6: {"scene": scene_corner, "rot": -90},
	12: {"scene": scene_corner, "rot": 180},
	9: {"scene": scene_corner, "rot": 90},
	7: {"scene": scene_t_junction, "rot": 0},
	14: {"scene": scene_t_junction, "rot": -90},
	13: {"scene": scene_t_junction, "rot": 180},
	11: {"scene": scene_t_junction, "rot": 90},
	15: {"scene": scene_cross, "rot": 0}
}

func calculate_road_mask(grid_pos: Vector2i) -> int:
	var mask = 0
	if _is_road(grid_pos + Vector2i(0, -1)): mask += 1 # North
	if _is_road(grid_pos + Vector2i(1, 0)): mask += 2  # East
	if _is_road(grid_pos + Vector2i(0, 1)): mask += 4  # South
	if _is_road(grid_pos + Vector2i(-1, 0)): mask += 8 # West
	return mask

func _is_road(check_pos: Vector2i) -> bool:
	if GameState.city_grid.has(check_pos):
		return GameState.city_grid[check_pos]["id"].begins_with("road_")
	return false
