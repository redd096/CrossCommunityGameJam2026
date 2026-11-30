extends Node

@export var start : Button
@export var quit : Button


func _on_start() -> void:
	# show instructions first, that scene then loads the game
	get_tree().change_scene_to_file("res://Scenes/instructions_scene.tscn")


func _on_quit() -> void:
	get_tree().quit()


func _ready() -> void:
	start.pressed.connect(_on_start)
	quit.pressed.connect(_on_quit)
