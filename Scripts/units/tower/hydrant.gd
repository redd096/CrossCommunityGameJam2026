extends Node3D
class_name Hydrant

## Water cannon on towers roof. [br]
## The tower attack state turns it toward the attacked unit and toggles the water particles

@export var rotating_turret: Node3D ## rotating part of the hydrant
@export var spawn_point: Node3D ## where water comes out
@export var water_particles: CPUParticles3D ## water particles
@export var travel_time: float = 0.35 ## seconds for water to reach the target
@export var target_height: float = 0.5 ## aim at this height above the target origin


func _ready() -> void:
	# keep particles lifetime and travel time in sync, so drops die where the target is
	water_particles.lifetime = travel_time


## Turn the rotating_turret toward the target (only Y Axis) and set the water velocity to reach it
func aim_at(target_position: Vector3) -> void:
	# aim at target (ignore y)
	var flat_target := Vector3(target_position.x, rotating_turret.global_position.y, target_position.z)
	if flat_target.is_equal_approx(rotating_turret.global_position):
		return
	# use_model_front = true, because model use +Z instead of -Z as forward
	rotating_turret.look_at(flat_target, Vector3.UP, true)

	# rotate also particle, but without ignore y, because we need to hit the target
	var aim_point := target_position + Vector3.UP * target_height
	water_particles.global_position = spawn_point.global_position
	water_particles.look_at(aim_point, Vector3.UP, true)

	# set velocity to cover the distance in travel_time
	var speed := spawn_point.global_position.distance_to(aim_point) / travel_time
	water_particles.initial_velocity_min = speed
	water_particles.initial_velocity_max = speed


## Start or stop spraying water
func set_spraying(value: bool) -> void:
	water_particles.emitting = value
