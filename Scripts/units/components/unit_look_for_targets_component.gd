extends Node
class_name UnitLookForTargetsComponent

## Component that look for possible targets


#region distance on path

## The unit that owns this component (root of the unit scene), used to read its current node/path
@export var owner_unit: OrphanUnit
@export var distance: float = 10.0


## Set attack range
func set_distance(dist: float) -> void:
	distance = dist


## Check target is still in range and on the same path
func is_in_area_and_path(target: OrphanUnit) -> bool:
	# check target is still alive, in range, and still on this path
	return target != null and _is_valid_target(target, target.faction) and _get_units_on_path().has(target)


## Check there are any targets in range and on the same path
func are_there_targets_on_path(faction_to_check: UnitUtilities.ECharacterFaction) -> bool:
	for unit: OrphanUnit in _get_units_on_path():
		if _is_valid_target(unit, faction_to_check):
			return true

	return false


## Return the closest target in range and on the same path
func find_target_on_path(faction_to_check: UnitUtilities.ECharacterFaction) -> OrphanUnit:
	# keep only valid units of the requested faction
	var targets: Array[Node3D] = []
	for unit: OrphanUnit in _get_units_on_path():
		if _is_valid_target(unit, faction_to_check):
			targets.append(unit)

	# then pick the best one
	return FightUtilities.get_best_target_in_list(owner_unit.global_position, targets) as OrphanUnit


## Target is: alive, of this faction, not this unit, and inside distance
func _is_valid_target(target: OrphanUnit, faction_to_check: UnitUtilities.ECharacterFaction) -> bool:
	return target != null and target != owner_unit and target.is_alive \
		and target.faction == faction_to_check \
		# check just distance, not along the path curve
		and owner_unit.global_position.distance_squared_to(target.global_position) <= distance * distance


## Every unit that this unit can reach. [br]
## If unit is on the node, check if targets are on the same node or every path starting from this node. [br]
## If unit is on a path, check if targets are on start node, end node, or along the path
func _get_units_on_path() -> Array[OrphanUnit]:
	var units: Array[OrphanUnit] = []
	var map_node: MapNode = owner_unit.current_map_node
	var map_path: MapPath = owner_unit.current_map_path

	# not on the map (e.g. dead)
	if map_node == null:
		return units

	# on a node: units on this node, and on every path connected to it
	if map_path == null:
		units.append_array(map_node.get_units_on_this_node())
		for path: MapPath in map_node.paths:
			units.append_array(_get_units_on_both_directions(path))

	# on a path: units on both its nodes, and along the path
	else:
		units.append_array(map_path.start_node.get_units_on_this_node())
		units.append_array(map_path.end_node.get_units_on_this_node())
		units.append_array(_get_units_on_both_directions(map_path))

	return units


## Units are saved on the node they started from, so we need to read both nodes to know every unit on a path
func _get_units_on_both_directions(path: MapPath) -> Array[OrphanUnit]:
	var units: Array[OrphanUnit] = []
	units.append_array(path.start_node.get_units_on_this_path(path))
	units.append_array(path.end_node.get_units_on_this_path(path))
	return units

#endregion


#region area 3d

@export var targets_area: Area3D
@export var targets_shape: CollisionShape3D ## shape of targets_area


## Set radius of the area
func set_radius(radius: float) -> void:
	# create a new shape, because the one in the scene is shared between every unit
	var shape := SphereShape3D.new()
	shape.radius = radius
	targets_shape.shape = shape


## Is this unit still in area?
func is_in_area(target: OrphanUnit) -> bool:
	return target and target.is_alive and targets_area.overlaps_body(target)


## Check in area if there are units of this faction
func are_there_targets(faction_to_check: UnitUtilities.ECharacterFaction) -> bool:
	for body: Node3D in FightUtilities.find_targets_in_area(targets_area):
		var unit: OrphanUnit = body as OrphanUnit
		if unit and unit.is_alive and unit.faction == faction_to_check:
			return true
	
	return false


## Return the closest unit of this faction in area
func find_target(faction_to_check: UnitUtilities.ECharacterFaction) -> OrphanUnit:
	# keep only units of the requested faction
	var targets: Array[Node3D] = []
	for body: Node3D in FightUtilities.find_targets_in_area(targets_area):
		var unit: OrphanUnit = body as OrphanUnit
		if unit and unit.is_alive and unit.faction == faction_to_check:
			targets.append(unit)

	# then pick the best one
	return FightUtilities.get_best_target_in_list(targets_area.global_position, targets) as OrphanUnit

#endregion
