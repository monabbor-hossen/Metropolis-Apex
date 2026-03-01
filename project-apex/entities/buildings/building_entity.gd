extends Node3D
# res://entities/buildings/building_entity.gd
# PROJECT APEX: Building Visuals & Damage Router

@onready var intact_mesh: MeshInstance3D = $BuildingMesh
@onready var ruined_mesh: MeshInstance3D = $RuinedMesh
@onready var health_component: Node = $HealthComponent

var my_grid_pos: Vector2i

func _ready() -> void:
	# Calculate our grid position mathematically so we don't need physics colliders
	my_grid_pos = GridMath.world_to_grid(global_position)
	
	# Listen for global artillery strikes
	GameState.strike_launched.connect(_on_strike_launched)
	
	# Listen to our own Health Component
	health_component.died.connect(_on_death)

func _on_strike_launched(target_grid_pos: Vector2i, damage: int) -> void:
	# If the bomb falls on our exact mathematical coordinate, we take damage
	if target_grid_pos == my_grid_pos:
		health_component.take_damage(damage)

func _on_death() -> void:
	# 1. The Mobile-Optimized Model Swap
	intact_mesh.visible = false
	ruined_mesh.visible = true
	
	# 2. Stop the building from generating money!
	var income_node = get_node_or_null("IncomeComponent")
	if income_node:
		income_node.queue_free()
		
	print("Building at %s destroyed!" % my_grid_pos)
