extends Node
# res://core/game_state.gd
# PROJECT APEX: Central State Manager

# ---------------------------------------------------------
# Signals for UI and Systems to react to state changes
# ---------------------------------------------------------
signal road_updated(grid_pos: Vector2i)
signal resources_updated(new_amount: int)
signal building_placed(grid_pos: Vector2i, building_id: String)
signal combat_state_changed(is_combat: bool)
# Add this near your other signals at the top of game_state.gd
signal economy_tick
# ---------------------------------------------------------
# Local State (Shadows the Server State)
# ---------------------------------------------------------
var current_funds: int = 10000
var is_in_combat_mode: bool = false

# Dictionary to store the layout of the city. 
# Key: Vector2i (Grid Coordinate), Value: Dictionary (Building Data)
var city_grid: Dictionary = {}


# Replace your current _ready() function with this:
func _ready() -> void:
	print("Project Apex: GameState Initialized.")
	
	# Create a single global timer via code (O(1) complexity for our whole economy)
	var eco_timer = Timer.new()
	eco_timer.wait_time = 2.0 # The economy updates every 2 seconds
	eco_timer.autostart = true
	# When the timer hits 0, it emits our custom signal and restarts
	eco_timer.timeout.connect(func(): economy_tick.emit()) 
	add_child(eco_timer)
# ---------------------------------------------------------
# RPC-Ready Action Functions
# ---------------------------------------------------------
# In a fully server-authoritative setup, this function would 
# send an RPC request. We simulate the local validation here.
func request_build_structure(grid_pos: Vector2i, building_id: String, cost: int) -> bool:
	if current_funds < cost:
		print("State: Insufficient funds.")
		return false
	
	if city_grid.has(grid_pos):
		print("State: Grid position already occupied.")
		return false
		
	# In the future, this is where we yield to an API call or Firebase sync:
	# await NetworkManager.verify_build_with_server(...)
	
	# Local Simulation (Assuming server approved)
	_commit_build_structure(grid_pos, building_id, cost)
	return true

# Internal function executed ONLY after server validation (or local pass)
func _commit_build_structure(grid_pos: Vector2i, building_id: String, cost: int) -> void:
	current_funds -= cost
	city_grid[grid_pos] = {
		"id": building_id,
		"level": 1,
		"health": 100 # Will be tied to HealthComponent later
	}
	
	resources_updated.emit(current_funds)
	building_placed.emit(grid_pos, building_id)
	print("State: Building [%s] placed at %s." % [building_id, grid_pos])
	
	# 1. Add this at the top with your other signals:
signal strike_launched(grid_pos: Vector2i, damage: int)

# 2. Add this new function at the very bottom of the script:
func request_strike(grid_pos: Vector2i, damage: int) -> void:
	# Only launch a strike if there is actually a building there
	if city_grid.has(grid_pos):
		print("State: Artillery strike inbound on grid %s!" % grid_pos)
		strike_launched.emit(grid_pos, damage)
