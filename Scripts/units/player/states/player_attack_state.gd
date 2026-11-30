extends State
class_name PlayerAttackState

## Attack State: stay still for a few seconds (attack animation), then destroy the closest target found in area. [br]
## Then continue along the path, or go back to idle if there isn't a path

@export var attack_delay: float = 0.2 ## seconds to stay still before attacking the target

## Play "Attack" animation for every attack
@export var animation_tree: AnimationTree

@export_group("Projectile (optional)")
## If set, every attack throws this scene from projectile_spawn_point to the target. [br]
## It's only visual: it lands exactly when the damage is applied (at attack_delay)
@export var projectile_scene: PackedScene
@export var projectile_spawn_point: Node3D ## e.g. a BoneAttachment3D on the foot
@export var projectile_launch_time: float = 0.2 ## seconds after the attack starts when the projectile leaves (e.g. the kick frame)
@export var projectile_target_height: float = 1.0 ## aim at this height above the target origin

var sm: PlayerStateMachineComponent
var _target: OrphanUnit
var _attack_timer: float = 0.0
var _projectile_launched: bool = false


func _enter_state() -> void:
	sm = state_machine as PlayerStateMachineComponent
	# keep this position, nobody can move this unit during the attack
	sm.movement_component.stop(sm.unit)
	# reset values
	_start_attack()
	# find closest target
	_target = sm.look_for_targets_component.find_target_on_path(UnitUtilities.ECharacterFaction.ENEMY)


func _physics_process_state(delta: float) -> void:
	# target destroyed or out of range: go back
	if _target == null or not sm.look_for_targets_component.is_in_area_and_path(_target):
		_back_to_previous_state()
		return

	# when timer is completed, attack the target
	_attack_timer += delta

	# throw the projectile once per attack, timed to land when the damage is applied
	if projectile_scene and not _projectile_launched and _attack_timer > projectile_launch_time:
		_projectile_launched = true
		_launch_projectile(maxf(attack_delay - _attack_timer, 0.05))

	if _attack_timer > attack_delay:
		_target.receive_attack(sm.unit.faction, sm.unit.attack_damage, sm.unit.global_position)
		_start_attack()


func _back_to_previous_state() -> void:
	# if we were walking, continue along the path
	if sm.unit.current_map_path != null:
		sm.set_state(sm.move_state)
	# else, back to idle to decide what to do
	else:
		sm.set_state(sm.idle_state)


## Start attack animation and timer
func _start_attack() -> void:
	# reset values
	_attack_timer = 0.0
	_projectile_launched = false

	# and play Attack animation
	if animation_tree == null:
		return
	var root_state_machine: AnimationNodeStateMachine = animation_tree.tree_root as AnimationNodeStateMachine
	if root_state_machine and root_state_machine.has_node(&"Attack"): # check AnimationTree has an Attack animation
		var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")
		playback.start(&"Attack", true)


## Spawn the projectile and move it to the target in flight_time seconds
func _launch_projectile(flight_time: float) -> void:
	# add to the scene root, to avoid follow the unit, and survive if the unit dies
	var projectile: Node3D = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)

	# from projectile_spawn_point or unit position if not set
	var start: Vector3 = projectile_spawn_point.global_position if projectile_spawn_point else sm.unit.global_position
	projectile.global_position = start

	# tween
	var target: OrphanUnit = _target
	var tween: Tween = projectile.create_tween()
	tween.tween_method(_projectile_tween.bind(target, projectile, start), 0.0, 1.0, flight_time)
	
	# then destroy
	tween.tween_callback(projectile.queue_free)


## target is Node3D, but we use Variant to avoid errors if the target is destroyed when call this function
func _projectile_tween(weight: float, target: Variant, projectile: Node3D, start: Vector3) -> void:
	# follow the target: lerp from start to its current position
	if is_instance_valid(target) and target is Node3D:
		projectile.global_position = start.lerp((target as Node3D).global_position + Vector3.UP * projectile_target_height, weight)
