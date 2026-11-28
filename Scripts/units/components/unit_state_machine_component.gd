@abstract
extends StateMachine
class_name UnitStateMachineComponent

@export var unit: OrphanUnit

var formation_slot: Vector2

@abstract
func setup(troop: TroopResource, slot: Vector2) -> void


## Is there an ally, inside max_distance, already arrived on this node? (so it isn't walking on a path)
func is_near_unit_arrived_on_node(map_node: MapNode, max_distance: float) -> bool:
    # overlap on the layer of this unit. It can find also enemies or the floor, so check the faction
    for body: Node3D in FightUtilities.find_targets(unit, max_distance, unit.collision_layer):
        var ally: MovableOrphanUnit = body as MovableOrphanUnit
        # be sure it is a unit
        if ally != null \
            # of the same faction
            and ally.faction == unit.faction \
            # not this same object
            and ally != unit \
            # and on the same map_node (so reached it and it's also alive)
            and ally.current_map_node == map_node \
            # and is waiting for next path (if already it has another path, it is moving and we don't need to check it)
            and ally.current_map_path == null:
            return true

    return false
