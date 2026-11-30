extends Node3D
class_name MapNode

@export var default_faction : UnitUtilities.ECharacterFaction

@export_group("Paths from this node")
## every possible path from this node
@export var paths : Array[MapPath]

@export_group("Tower prefabs")
@export var empty_tower : TroopResource 	## OrphanUnit
@export var player_tower : TroopResource	## OrphanUnit
@export var enemy_tower : TroopResource		## OrphanUnit

@export_group("Player spawner")
@export var flag: Node3D ## shown when this is the selected spawner. This is placed in MapNode prefab

@export_group("Arrow Path")
@export var arrow_prefab : PackedScene ## PathPlayerSelector
@export var arrow_distance : float = 2.5 ## distance from this node, in meter along the path

signal on_conquisted_node(new_faction: UnitUtilities.ECharacterFaction)

var selected_path : MapPath ## path selected by the player, null when there isn't one or this node is no more of the player
var is_selected_spawner : bool ## is this the spawner selected by the player?
var current_faction: UnitUtilities.ECharacterFaction

## Array of units still on this node. The tower too.
var _current_units_on_this_node: Array[OrphanUnit]

## key: path that starts from this node; value: Array[OrphanUnit] on that path.
## Units that are moving on a path, starting from this node. 
## Units on the same path, but moving in reverse (from the other node to this one), are on the other node's dictionary
var _current_units_on_path_starting_from_this_node: Dictionary[MapPath, Array]

var _tower_offset : Vector2 ## tower offset from this node (x, z), read from the editor placeholder
var _tower_rotation : Vector3 ## tower local rotation, read from the editor placeholder
var _tower_visible : bool = true ## is tower visible? Read from the editor placeholder

var _current_unit : OrphanUnit ## the tower on this node
var _arrows : Array[PathPlayerSelector] ## one for every path

func _ready() -> void:
	# save placeholder offset, so every recreated tower is placed where it was put in scene
	var placeholder: Node3D = get_placeholder_tower(self)
	if placeholder:
		_tower_offset = Vector2(placeholder.position.x, placeholder.position.z)
		_tower_rotation = placeholder.rotation
		_tower_visible = placeholder.visible
	# on instantiate destroy editor tower placeholder
	var placeholders: Array[Node] = find_children("*", "OrphanUnit")
	for p: Node in placeholders: p.queue_free()
	# set faction and tower
	current_faction = default_faction
	_recreate_tower()
	# create disabled arrows
	_create_arrows()
	_update_arrows()


## Return the first editor tower placeholder of this node. [br]
## A tower added in scene (e.g. by PathGenerator) wins over the one in map_node prefab. [br]
## Because when PathGenerator calls queue_free, Godot doesn't really delete the prefab child
static func get_placeholder_tower(map_node: Node3D) -> Node3D:
	# find every OrphanUnit child (towers)
	var towers: Array[Node] = map_node.get_children().filter(func(child: Node) -> bool: return child is OrphanUnit)
	# try find tower added in scene 
	for tower: Node in towers:
		if tower.owner != map_node: # prefab children are owned by the MapNode instance, scene children by the scene root
			return tower
	# else, return the first tower found
	return towers[0] if not towers.is_empty() else null


## Kill tower and call on_tower_destroyed
func kill_tower(destroyer_faction: UnitUtilities.ECharacterFaction) -> void:
	if _current_unit:
		_current_unit.receive_attack(destroyer_faction, _current_unit.current_hp, Vector3.ZERO)


func on_tower_destroyed(destroyer_faction: UnitUtilities.ECharacterFaction) -> void:
	# change faction and emit signal
	current_faction = destroyer_faction
	_recreate_tower()
	on_conquisted_node.emit(destroyer_faction)
	# and disable selected path
	set_selected_path(null)


func _recreate_tower() -> void:
	# destroy previous tower
	if _current_unit:
		_current_unit.queue_free()

	var troop_resource : TroopResource
	# instantiate tower and initialize
	match (current_faction):
		UnitUtilities.ECharacterFaction.NONE:
			troop_resource = empty_tower
		UnitUtilities.ECharacterFaction.PLAYER:
			troop_resource = player_tower
		UnitUtilities.ECharacterFaction.ENEMY:
			troop_resource = enemy_tower

	_current_unit = troop_resource.troop_prefab.instantiate() as OrphanUnit
	add_child(_current_unit)
	_current_unit.setup(troop_resource, self, _tower_offset)
	_current_unit.rotation = _tower_rotation
	_current_unit.visible = _tower_visible

	# update the flag, because a new faction can change it
	_update_selected_spawner()


#region player selected spawner

## Show if this is the node currently selected as player spawner
func set_selected_spawner(selected: bool) -> void:
	is_selected_spawner = selected
	_update_selected_spawner()


func _update_selected_spawner() -> void:
	# show the flag only if the node is of the player
	flag.visible = is_selected_spawner and current_faction == UnitUtilities.ECharacterFaction.PLAYER

#endregion


#region player selected path

## Set the path that player's units on this node must follow
func set_selected_path(path: MapPath) -> void:
	selected_path = path
	_update_arrows()


func _create_arrows() -> void:
	# create an arrow for every path
	for path: MapPath in paths:
		var arrow: PathPlayerSelector = arrow_prefab.instantiate() as PathPlayerSelector
		add_child(arrow)
		arrow.setup(self, path, arrow_distance)
		_arrows.append(arrow)


func _update_arrows() -> void:
	for arrow: PathPlayerSelector in _arrows:
		# show arrows only if the node is of the player
		arrow.set_active(current_faction == UnitUtilities.ECharacterFaction.PLAYER)
		# and highlight selected one
		arrow.set_selected(arrow.map_path == selected_path)

#endregion


#region units on node

func get_units_on_this_node() -> Array[OrphanUnit]:
	return _current_units_on_this_node


func add_unit_to_this_node(unit: OrphanUnit) -> void:
	_current_units_on_this_node.append(unit)


func remove_unit_from_this_node(unit: OrphanUnit) -> void:
	_current_units_on_this_node.erase(unit)

#endregion


#region units on path

func get_units_on_this_path(path: MapPath) -> Array[OrphanUnit]:
	_init_units_on_this_path_dictionary(path)
	return _current_units_on_path_starting_from_this_node[path]


func add_unit_to_this_path(unit: OrphanUnit, path: MapPath) -> void:
	_init_units_on_this_path_dictionary(path)
	_current_units_on_path_starting_from_this_node[path].append(unit)


func remove_unit_from_this_path(unit: OrphanUnit, path: MapPath) -> void:
	_init_units_on_this_path_dictionary(path)
	_current_units_on_path_starting_from_this_node[path].erase(unit)


func _init_units_on_this_path_dictionary(path: MapPath) -> void:
	if not _current_units_on_path_starting_from_this_node.has(path):
		# typed var, so the dictionary understand it is a typed Array[OrphanUnit] and not a generic Array
		var units: Array[OrphanUnit] = []
		_current_units_on_path_starting_from_this_node[path] = units

#endregion
