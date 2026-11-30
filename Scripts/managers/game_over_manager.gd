extends Node
class_name GameOverManager

## Win and lose conditions: the game ends when the player base or the enemy base is conquered

@export var player_manager: PlayerManager ## its start spawner is the player base
@export var enemy_manager: EnemyManager ## its spawner is the enemy base

signal on_win()
signal on_lose()

var _is_game_ended: bool


func _ready() -> void:
	# register to events
	player_manager.start_selected_spawner.on_conquisted_node.connect(_on_player_base_conquered)
	enemy_manager.spawner.on_conquisted_node.connect(_on_enemy_base_conquered)


func _on_player_base_conquered(new_faction: UnitUtilities.ECharacterFaction) -> void:
	# do only once
	if _is_game_ended:
		return

	# player base is no more of the player: lose
	if new_faction != UnitUtilities.ECharacterFaction.PLAYER:
		_is_game_ended = true
		on_lose.emit()


func _on_enemy_base_conquered(new_faction: UnitUtilities.ECharacterFaction) -> void:
	# do only once
	if _is_game_ended:
		return

	# enemy base is no more of the enemy: win
	if new_faction != UnitUtilities.ECharacterFaction.ENEMY:
		_is_game_ended = true
		on_win.emit()
