extends UnitStateMachineComponent
class_name TowerStateMachineComponent

## StateMachine for tower units

# components
@export var look_for_targets_component: UnitLookForTargetsComponent
@export var health_component: UnitHealthComponent
# states
@export var idle_state: TowerIdleState
@export var attack_state: TowerAttackState
# visuals
@export var hydrant: Hydrant ## water cannon on the roof

var enemy_faction: UnitUtilities.ECharacterFaction

func setup(troop: TroopResource, slot: Vector2) -> void:
	# set components stats
	look_for_targets_component.set_distance(troop.attack_range)
	health_component.init(unit)
	attack_state.attack_delay = troop.attack_delay
	
	# set enemy faction for this tower
	if (unit.faction == UnitUtilities.ECharacterFaction.ENEMY):
		enemy_faction = UnitUtilities.ECharacterFaction.PLAYER
	else:
		enemy_faction = UnitUtilities.ECharacterFaction.ENEMY

	# set slot
	formation_slot = slot

	# by default, start in idle state
	set_state(idle_state)
