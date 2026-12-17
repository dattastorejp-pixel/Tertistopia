extends RefCounted
class_name MetaUpgradeTreeLayout

# Deterministic, catalogue-driven layout. Positions are presentation data only;
# the CSV remains the sole source of prerequisite relationships.
const HUB_ROOT_RADIUS := 220.0
const BRANCH_ROOT_RADIUS := 720.0
const HUB_RADIAL_STEP := 72.0
const BRANCH_RADIAL_STEP := 72.0
const BRANCH_WEDGE := 70.0 * PI / 180.0
const FORK_OFFSET := 12.0 * PI / 180.0
const FORK_HALF_SECTOR := 5.0 * PI / 180.0

const BRANCH_AXES := {
	"tides": -3.0 * PI / 4.0,
	"tempest": -PI / 4.0,
	"ember": PI / 4.0,
	"verdant": 3.0 * PI / 4.0
}

const TBD_PREREQUISITE := "TBD (Central Hub)"


static func build_layout(nodes: Array[Dictionary]) -> Dictionary:
	var result := {
		"positions": {},
		"depths": {},
		"edges": [],
		"tbd_nodes": [],
		"clusters": [],
		"errors": []
	}
	var nodes_by_id: Dictionary = {}
	var nodes_by_branch: Dictionary = {}
	var parents_by_id: Dictionary = {}
	var children_by_id: Dictionary = {}
	var primary_parent: Dictionary = {}

	for node in nodes:
		var node_id := str(node.get("id", ""))
		var branch_id := str(node.get("branch", ""))
		if node_id.is_empty():
			result.errors.append("Layout received a node with an empty ID.")
			continue
		if nodes_by_id.has(node_id):
			result.errors.append("Layout received duplicate node ID: %s." % node_id)
			continue
		nodes_by_id[node_id] = node
		if not nodes_by_branch.has(branch_id):
			nodes_by_branch[branch_id] = []
		nodes_by_branch[branch_id].append(node)
		parents_by_id[node_id] = []
		children_by_id[node_id] = []

	for node in nodes:
		var node_id := str(node.get("id", ""))
		if not nodes_by_id.has(node_id):
			continue
		var branch_id := str(node.get("branch", ""))
		var has_tbd := false
		for prerequisite_value in node.get("prerequisite_ids", []):
			var prerequisite_id := str(prerequisite_value)
			if prerequisite_id == TBD_PREREQUISITE:
				has_tbd = true
				continue
			if not nodes_by_id.has(prerequisite_id):
				result.errors.append("%s references missing prerequisite %s." % [node_id, prerequisite_id])
				continue
			var prerequisite: Dictionary = nodes_by_id[prerequisite_id]
			if str(prerequisite.get("branch", "")) != branch_id:
				result.errors.append("%s has a cross-branch prerequisite %s." % [node_id, prerequisite_id])
				continue
			parents_by_id[node_id].append(prerequisite_id)
			result.edges.append({"from": prerequisite_id, "to": node_id})
		if has_tbd:
			result.tbd_nodes.append(node_id)
			if not parents_by_id[node_id].is_empty():
				result.errors.append("%s has both unresolved and resolved prerequisites." % node_id)

	var depth_state: Dictionary = {}
	for node in nodes:
		var node_id := str(node.get("id", ""))
		if nodes_by_id.has(node_id):
			_resolve_depth(node_id, parents_by_id, depth_state, result.depths, result.errors)

	if not result.errors.is_empty():
		return result

	for node in nodes:
		var node_id := str(node.get("id", ""))
		if not nodes_by_id.has(node_id):
			continue
		var parents: Array = parents_by_id[node_id]
		if parents.is_empty():
			continue
		var candidates: Array = parents.duplicate()
		candidates.sort()
		var selected_parent := str(candidates[0])
		for candidate_value in candidates:
			var candidate := str(candidate_value)
			if int(result.depths.get(candidate, 0)) > int(result.depths.get(selected_parent, 0)):
				selected_parent = candidate
		primary_parent[node_id] = selected_parent
		children_by_id[selected_parent].append(node_id)

	for parent_id in children_by_id:
		children_by_id[parent_id].sort()

	var subtree_weights: Dictionary = {}
	for node in nodes:
		var node_id := str(node.get("id", ""))
		if nodes_by_id.has(node_id):
			_subtree_weight(node_id, children_by_id, subtree_weights)

	for branch_id in ["central_hub", "tides", "tempest", "ember", "verdant"]:
		var branch_nodes: Array = nodes_by_branch.get(branch_id, [])
		if branch_nodes.is_empty():
			continue
		var roots: Array[String] = []
		for node in branch_nodes:
			var node_id := str(node.get("id", ""))
			if not primary_parent.has(node_id):
				roots.append(node_id)
		roots.sort()
		if roots.is_empty():
			result.errors.append("%s has no layout roots; graph may contain a cycle." % branch_id)
			continue

		if branch_id == "central_hub":
			var slot_width := TAU / float(roots.size())
			for i in range(roots.size()):
				var angle := -PI * 0.5 + float(i) * slot_width
				_assign_subtree(
					roots[i], angle - slot_width * 0.5, angle + slot_width * 0.5,
					branch_id, children_by_id, subtree_weights, result.depths, result.positions, nodes_by_id
				)
		else:
			var axis: float = BRANCH_AXES[branch_id]
			var keystone_id := ""
			for candidate in branch_nodes:
				if str(candidate.get("node_type", "")) == "Grand Keystone":
					keystone_id = str(candidate.get("id", ""))
					break
			var keystone_prerequisites: Array = nodes_by_id.get(keystone_id, {}).get("prerequisite_ids", [])
			var roots_feed_keystone := roots.size() == 2 and not keystone_id.is_empty()
			for root_id in roots:
				if not keystone_prerequisites.has(root_id):
					roots_feed_keystone = false
					break

			if roots_feed_keystone:
				# Two independent entry roots converge on one Keystone. Keep both
				# roots visible at the entry ring and lay the shared trunk centrally.
				var sorted_roots: Array = roots.duplicate()
				sorted_roots.sort()
				for i in range(sorted_roots.size()):
					var root_angle := axis + (-FORK_OFFSET if i == 0 else FORK_OFFSET)
					var root_radius := BRANCH_ROOT_RADIUS
					result.positions[sorted_roots[i]] = Vector2(cos(root_angle), sin(root_angle)) * root_radius
				_assign_subtree(
					keystone_id, axis - BRANCH_WEDGE * 0.5, axis + BRANCH_WEDGE * 0.5,
					branch_id, children_by_id, subtree_weights, result.depths, result.positions, nodes_by_id
				)
			else:
				var slot_width := BRANCH_WEDGE / float(roots.size())
				for i in range(roots.size()):
					var sector_start := axis - BRANCH_WEDGE * 0.5 + float(i) * slot_width
					var sector_end := sector_start + slot_width
					_assign_subtree(
						roots[i], sector_start, sector_end,
						branch_id, children_by_id, subtree_weights, result.depths, result.positions, nodes_by_id
					)

	# Decorative cluster bounds are derived from genuine graph junctions.
	# They never add, remove, or alter prerequisite relationships.
	for anchor_id in children_by_id:
		var member_ids: Array = children_by_id[anchor_id]
		if member_ids.size() < 2 or not result.positions.has(anchor_id):
			continue
		var anchor_pos: Vector2 = result.positions[anchor_id]
		var cluster_radius := 0.0
		for member_value in member_ids:
			var member_id := str(member_value)
			if result.positions.has(member_id):
				cluster_radius = maxf(cluster_radius, anchor_pos.distance_to(result.positions[member_id]))
		if cluster_radius >= 34.0:
			result.clusters.append({"anchor_id": anchor_id, "center": anchor_pos, "radius": cluster_radius + 34.0, "branch": str(nodes_by_id[anchor_id].get("branch", ""))})

	return result


static func _resolve_depth(
	node_id: String,
	parents_by_id: Dictionary,
	state: Dictionary,
	depths: Dictionary,
	errors: Array
) -> int:
	var current_state := int(state.get(node_id, 0))
	if current_state == 2:
		return int(depths.get(node_id, 0))
	if current_state == 1:
		errors.append("Prerequisite cycle encountered while laying out %s." % node_id)
		return 0
	state[node_id] = 1
	var parents: Array = parents_by_id.get(node_id, [])
	var depth := 0
	for parent_value in parents:
		var parent_id := str(parent_value)
		depth = maxi(depth, _resolve_depth(parent_id, parents_by_id, state, depths, errors) + 1)
	state[node_id] = 2
	depths[node_id] = depth
	return depth


static func _subtree_weight(node_id: String, children_by_id: Dictionary, weights: Dictionary) -> int:
	if weights.has(node_id):
		return int(weights[node_id])
	var children: Array = children_by_id.get(node_id, [])
	if children.is_empty():
		weights[node_id] = 1
		return 1
	var total := 0
	for child_value in children:
		total += _subtree_weight(str(child_value), children_by_id, weights)
	weights[node_id] = maxi(1, total)
	return int(weights[node_id])


static func _assign_subtree(
	node_id: String,
	sector_start: float,
	sector_end: float,
	branch_id: String,
	children_by_id: Dictionary,
	subtree_weights: Dictionary,
	depths: Dictionary,
	positions: Dictionary,
	nodes_by_id: Dictionary
) -> void:
	var angle := (sector_start + sector_end) * 0.5
	var depth := int(depths.get(node_id, 0))
	var root_radius := HUB_ROOT_RADIUS if branch_id == "central_hub" else BRANCH_ROOT_RADIUS
	var step := HUB_RADIAL_STEP if branch_id == "central_hub" else BRANCH_RADIAL_STEP
	var radius := root_radius + float(depth) * step
	positions[node_id] = Vector2(cos(angle), sin(angle)) * radius

	var children: Array = children_by_id.get(node_id, [])
	if children.is_empty():
		return

	# A true two-choice fork is mirrored around its branch axis. This affects
	# only its angular presentation; graph depth and prerequisite edges stay fixed.
	var is_fork_pair := branch_id != "central_hub" and children.size() == 2
	if is_fork_pair:
		for child_value in children:
			var child_id := str(child_value)
			# Fork nodes are the only pair deliberately pinned to mirrored lanes.
			if str(nodes_by_id.get(child_id, {}).get("node_type", "")) != "Exclusive Fork":
				is_fork_pair = false
				break
	if is_fork_pair:
		var axis: float = BRANCH_AXES[branch_id]
		var sorted_children: Array = children.duplicate()
		sorted_children.sort()
		_assign_subtree(
			str(sorted_children[0]), axis - FORK_OFFSET - FORK_HALF_SECTOR,
			axis - FORK_OFFSET + FORK_HALF_SECTOR, branch_id,
			children_by_id, subtree_weights, depths, positions, nodes_by_id
		)
		_assign_subtree(
			str(sorted_children[1]), axis + FORK_OFFSET - FORK_HALF_SECTOR,
			axis + FORK_OFFSET + FORK_HALF_SECTOR, branch_id,
			children_by_id, subtree_weights, depths, positions, nodes_by_id
		)
		return

	var total_weight := 0
	for child_value in children:
		total_weight += int(subtree_weights.get(str(child_value), 1))
	var cursor := sector_start
	for child_value in children:
		var child_id := str(child_value)
		var child_weight := int(subtree_weights.get(child_id, 1))
		var child_span := (sector_end - sector_start) * float(child_weight) / float(maxi(1, total_weight))
		_assign_subtree(
			child_id, cursor, cursor + child_span, branch_id,
			children_by_id, subtree_weights, depths, positions, nodes_by_id
		)
		cursor += child_span

