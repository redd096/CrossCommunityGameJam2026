extends CharacterBody3D
class_name OrphanUnit

## Base script for a Unit
@export var state_machine: UnitStateMachineComponent

var is_alive: bool
var faction: UnitUtilities.ECharacterFaction
var current_hp : float
var attack_damage : float

var current_map_node: MapNode
var current_map_path: MapPath


## Set stats, place the unit on its formation slot, then start the state machine [br]
## troop_resource: the resource with the stats of this unit [br]
## formation_slot: x = side offset (column), y = distance (row). See MovementUtilities.get_formation_offsets
func setup(troop_resource: TroopResource, map_node: MapNode, formation_slot: Vector2) -> void:
	is_alive = true

	# set values
	faction = troop_resource.faction
	current_hp = troop_resource.health
	attack_damage = troop_resource.attack_damage

	set_new_node_and_path(map_node, null)

	# set position
	global_position = map_node.global_position
	global_position += Vector3(formation_slot.x, 0, formation_slot.y)

	# start statemachine
	if (state_machine):
		state_machine.setup(troop_resource, formation_slot)


## Called when an enemy attacks this unit
func receive_attack(attacker_faction: UnitUtilities.ECharacterFaction, damage : float, _from_position: Vector3) -> void:
	# already destroyed
	if current_hp <= 0.0:
		return

	current_hp = maxf(current_hp - damage, 0.0)

	# dead
	if current_hp <= 0.0:
		is_alive = false
		# stop the states
		if (state_machine):
			state_machine.set_state(null)
		# on die
		on_die(attacker_faction, damage, _from_position)
		# remove from the node/path list
		set_new_node_and_path(null, null)


func on_die(attacker_faction: UnitUtilities.ECharacterFaction, _damage : float, _from_position: Vector3) -> void:
	# destroy tower and instantiate new for the other faction
	if current_map_node:
		current_map_node.on_tower_destroyed(attacker_faction)


func set_new_node_and_path(map_node: MapNode, path: MapPath) -> void:
	if current_map_node:
		# remove from previous path
		if current_map_path:
			current_map_node.remove_unit_from_this_path(self, current_map_path)
		# or from previous node
		else:
			current_map_node.remove_unit_from_this_node(self)

	current_map_node = map_node
	current_map_path = path

	if current_map_node:
		# add to new path
		if current_map_path:
			current_map_node.add_unit_to_this_path(self, current_map_path)
		# or new node
		else:
			current_map_node.add_unit_to_this_node(self)
