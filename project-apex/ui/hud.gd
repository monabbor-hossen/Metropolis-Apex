extends CanvasLayer
# res://ui/hud.gd
# PROJECT APEX: UI Sync

@onready var funds_label: Label = $FundsLabel

func _ready() -> void:
	# Connect to the State Manager to listen for money changes
	GameState.resources_updated.connect(_update_funds_display)
	
	# Force an immediate update so it shows our starting 10,000
	_update_funds_display(GameState.current_funds)

func _update_funds_display(new_amount: int) -> void:
	funds_label.text = "Funds: $" + str(new_amount)
