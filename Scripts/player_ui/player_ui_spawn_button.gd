class_name PlayerUISpawnButton extends Button
## Button showed in PlayerUI to spawn troops

@export var button: Button

var troop: TroopResource ## troop spawned by this button
var _on_click_callback: Callable


func _ready() -> void:
	# register event
	button.pressed.connect(_on_click)


## Save values and update ui
func setup(new_troop: TroopResource, on_click_callback: Callable) -> void:
	troop = new_troop
	_on_click_callback = on_click_callback

	button.text = str(troop.troop_name, "\n", troop.cost, "p")
	button.icon = troop.icon


func _on_click() -> void:
	# when button is clicked, call callback
	if _on_click_callback:
		_on_click_callback.call(troop)
	
