extends OrphanUnit
class_name MovableOrphanUnit

## Base class for a movable unit, used by Player and Enemy

@export var spawn_height: float = 1.0 ## fix spawn height, to avoid see unit half in the ground
@export var ragdoll: UnitRagdollComponent

var animation_index: int

func _ready() -> void:
	# random index used by the AnimationTree to pick between animation variants (e.g. Idle/Idle_2, Attack/Kick)
	animation_index = randi_range(0, 1)


func on_die(_attacker_faction: UnitUtilities.ECharacterFaction, _damage : float, from_position: Vector3) -> void:
	# super.on_die(_attacker_faction, _damage, from_position)

	# destroy with ragdoll animation
	if ragdoll:
		var direction: Vector3 = global_position - from_position
		ragdoll.death_animation(direction)
	# or just destroy
	else:
		queue_free()
