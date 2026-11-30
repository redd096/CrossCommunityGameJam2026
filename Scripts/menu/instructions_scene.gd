extends Control
class_name InstructionsScene

## Instructions screen shown between main menu and game: any click or key press loads the game

func _input(event: InputEvent) -> void:
	# start on any mouse click 
	var is_click: bool = event is InputEventMouseButton and event.pressed
	# or key press (ignore releases, echoes and mouse motion)
	var is_key: bool = event is InputEventKey and event.pressed and not event.echo

	if is_click or is_key:
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file("res://Scenes/game_scene.tscn")
