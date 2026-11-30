extends Control

@export var resume : Button
@export var main : Button


func _on_resume() -> void:
	visible = false
	get_tree().paused = false


func _on_main() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu_scene.tscn")


func _ready() -> void:
	visible = false
	resume.pressed.connect(_on_resume)
	main.pressed.connect(_on_main)
