extends Node

@export var start : Button
@export var quit : Button


func on_start() -> void:
	get_tree().change_scene_to_file("res://Scenes/game_scene.tscn")


func on_quit() -> void:
	get_tree().quit()


func _ready() -> void:
	start.pressed.connect(on_start)
	quit.pressed.connect(on_quit)
