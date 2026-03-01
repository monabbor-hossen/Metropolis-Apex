extends Node
class_name HealthComponent
# res://components/health_component.gd
# PROJECT APEX: Decoupled Health & Damage Logic

signal health_changed(new_health: int, max_health: int)
signal died

@export var max_health: int = 100
var current_health: int

func _ready() -> void:
	current_health = max_health

func take_damage(amount: int) -> void:
	if current_health <= 0:
		return # Already dead
		
	current_health -= amount
	health_changed.emit(current_health, max_health)
	
	if current_health <= 0:
		died.emit()
