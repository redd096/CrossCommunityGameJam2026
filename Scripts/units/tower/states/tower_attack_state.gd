extends State
class_name TowerAttackState

## Attack State: stay still for a few seconds (attack animation), then destroy the closest target found in area. [br]
## Then continue along the path, or go back to idle if there isn't a path

@export var attack_delay: float = 0.2 ## seconds to stay still before attacking the target

var sm: TowerStateMachineComponent
var _target: OrphanUnit
var _attack_timer: float = 0.0


func _enter_state() -> void:
	sm = state_machine as TowerStateMachineComponent
	# reset values
	_attack_timer = 0.0
	# find closest target
	_target = sm.look_for_targets_component.find_target_on_path(sm.enemy_faction)

func _exit_state() -> void:
	# stop the water
	if sm.hydrant:
		sm.hydrant.set_spraying(false)


func _physics_process_state(delta: float) -> void:
	# target destroyed or out of range: go back
	if _target == null or not sm.look_for_targets_component.is_in_area_and_path(_target):
		_back_to_previous_state()
		return

	# aim at the target, and continue to spray
	if sm.hydrant:
		sm.hydrant.aim_at(_target.global_position)
		sm.hydrant.set_spraying(true)

	# when timer is completed, attack the target
	_attack_timer += delta
	if _attack_timer > attack_delay:
		_attack_timer = 0.0
		_target.receive_attack(sm.unit.faction, sm.unit.attack_damage, sm.unit.global_position)


func _back_to_previous_state() -> void:
	# back to idle to decide what to do
	sm.set_state(sm.idle_state)
