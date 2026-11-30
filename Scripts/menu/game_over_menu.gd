extends Control

@export var play : Button
@export var main : Button
@export var victory : Control
@export var loss : Control


func set_win() -> void:
	victory.visible = true
	loss.visible = false


func set_lose() -> void:
	victory.visible = false
	loss.visible = true


func _on_play() -> void:
	visible = false
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu_scene.tscn")


func _ready() -> void:
	visible = false
	play.pressed.connect(_on_play)
	main.pressed.connect(_on_main)
