extends Node
class_name IncomeComponent
# res://components/income_component.gd
# PROJECT APEX: Modular Economy Generator

@export var income_amount: int = 15

func _ready() -> void:
	# Listen to the global heartbeat instead of running our own _process timer
	GameState.economy_tick.connect(_on_economy_tick)

func _on_economy_tick() -> void:
	# Add money to the global state
	GameState.current_funds += income_amount
	
	# Tell the rest of the game (like our UI) that our bank account changed
	GameState.resources_updated.emit(GameState.current_funds)
