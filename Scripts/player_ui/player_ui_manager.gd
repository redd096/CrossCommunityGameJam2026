class_name PlayerUIManager extends Control
## Manager used to update the UI of the player

@export var player_manager: PlayerManager
@export var game_over_manager: GameOverManager
@export var mana_slider: Slider
@export var mana_label: Label
@export var button_prefab: PackedScene ## PlayerUISpawnButton
@export var buttons_container: Control
@export var pause_menu : Control
@export var game_over_menu : Control
@export_group("Not enough mana feedback")
@export var error_color: Color = Color(1, 0.3, 0.3) ## color of mana bar and button when mana isn't enough
@export var shake_strength: float = 8.0 ## max pixels moved in a random direction
@export var shake_duration: float = 0.3 ## duration in seconds of the feedback
@export var shake_steps: int = 6 ## how many random steps during the shake

# tween runnings for feedbacks
var _not_enough_mana_feedbacks: Dictionary[Control, NotEnoughManaStruct]


func _input(_event: InputEvent) -> void :
	if (Input.is_action_just_pressed("pause")):
		get_tree().paused = true
		pause_menu.visible = true


func _ready() -> void:
	# connect events
	player_manager.on_update_mana.connect(set_mana)
	player_manager.on_not_enough_mana.connect(_on_not_enough_mana)
	game_over_manager.on_win.connect(_on_game_win)
	game_over_manager.on_lose.connect(_on_game_lose)
	# set default values
	set_mana(player_manager.current_mana, player_manager.max_mana)
	set_spawnable_troops(player_manager.spawnable_troops)


## Update mana slider
func set_mana(value: float, max_value: float) -> void:
	mana_slider.max_value = max_value
	mana_slider.value = value
	mana_label.text = str(value as int, " / ", max_value as int)


## Set buttons to spawn troops
func set_spawnable_troops(spawnable_troops: Array[TroopResource]) -> void:
	# clear previous buttons
	for child: Node in buttons_container.get_children():
		child.queue_free()
	
	# instantiate new buttons
	for troop: TroopResource in spawnable_troops:
		var new_button: PlayerUISpawnButton = button_prefab.instantiate() as PlayerUISpawnButton
		new_button.setup(troop, player_manager.try_spawn_troop)
		buttons_container.add_child(new_button)


#region not enough mana feedback

func _on_not_enough_mana(troop: TroopResource) -> void:
	# shake the mana bar and the button of the clicked troop
	_play_error_feedback(mana_slider)
	for button: Node in buttons_container.get_children():
		if button is PlayerUISpawnButton and button.troop == troop:
			_play_error_feedback(button)


## Flash red and shake it
func _play_error_feedback(control: Control) -> void:
	# if it's already shaking, stop and put it back
	var prev_struct: NotEnoughManaStruct = _not_enough_mana_feedbacks.get(control)
	if prev_struct:
		prev_struct.color_tween.kill()
		prev_struct.shake_tween.kill()
		control.position = prev_struct.start_position

	# create struct with tweens and start position (for reset)
	var color_tween: Tween = create_tween()
	var shake_tween: Tween = create_tween()
	var start_pos: Vector2 = control.position
	_not_enough_mana_feedbacks[control] = NotEnoughManaStruct.new(color_tween, shake_tween, start_pos)

	# color: set red, then tween to white
	control.modulate = error_color
	color_tween.tween_property(control, "modulate", Color.WHITE, shake_duration)

	# shake: tween to random directions, then back to origin
	var step_duration: float = shake_duration / (shake_steps + 1) # + 1 to go back to origin as last step
	var strength: float = shake_strength # reduce always the strength to make it weaker at every step
	for i: int in shake_steps:
		# random position around the origin
		var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		shake_tween.tween_property(control, "position", start_pos + offset, step_duration)
		# next step is weaker
		strength -= shake_strength / shake_steps
	# last step, back to origin
	shake_tween.tween_property(control, "position", start_pos, step_duration)


class NotEnoughManaStruct:
	var color_tween: Tween
	var shake_tween: Tween
	var start_position: Vector2

	func _init(color: Tween, shake: Tween, start_pos: Vector2) -> void:
		color_tween = color
		shake_tween = shake
		start_position = start_pos

#endregion


func _on_game_win() -> void:
	get_tree().paused = true
	game_over_menu.set_win()
	game_over_menu.visible = true


func _on_game_lose() -> void:
	get_tree().paused = true
	game_over_menu.set_lose()
	game_over_menu.visible = true
