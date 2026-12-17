extends RefCounted
class_name MetaUpgradeCatalogue

# The CSV is the single runtime source for all node definitions.
# Branch presentation metadata is intentionally kept separate from node data.
const DATA_PATH := "res://data/meta_upgrade_nodes.csv"
const EXTERNAL_PREREQUISITE := "TBD (Central Hub)"
const EXPECTED_BRANCH_COUNTS := {
	"central_hub": 51,
	"tides": 57,
	"tempest": 57,
	"ember": 64,
	"verdant": 69
}
const BRANCH_PRESENTATION := {
	"hub": {
		"title": "CENTRAL AETHER CORE",
		"subtitle": "Core enhancements available across every run.",
		"theme": "CORE",
		"color": Color("#C9A7FF")
	},
	"tides": {
		"title": "TIDES",
		"subtitle": "Water and earth • Defense and survival",
		"theme": "SURVIVAL",
		"color": Color("#55BDEB")
	},
	"tempest": {
		"title": "TEMPEST",
		"subtitle": "Wind and electric • Speed and action loop",
		"theme": "MOMENTUM",
		"color": Color("#8FD58B")
	},
	"ember": {
		"title": "EMBER",
		"subtitle": "Fire and chaos • Offense and reactions",
		"theme": "DESTRUCTION",
		"color": Color("#F08A62")
	},
	"verdant": {
		"title": "VERDANT",
		"subtitle": "Healing and economy • Long-term growth",
		"theme": "ABUNDANCE",
		"color": Color("#B6D879")
	}
}
const BRANCH_ORDER := ["central_hub", "tides", "tempest", "ember", "verdant"]

static var _loaded := false
static var _load_errors: Array[String] = []
static var _all_nodes: Array[Dictionary] = []
static var _nodes_by_id: Dictionary = {}
static var _nodes_by_branch: Dictionary = {}
static var _ordered_by_branch: Dictionary = {}
static var _before_by_branch: Dictionary = {}
static var _keystone_by_branch: Dictionary = {}
static var _forks_by_branch: Dictionary = {}

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		_load_errors.append("Could not open canonical catalogue: %s" % DATA_PATH)
		return
	var header := file.get_csv_line()
	var expected_header := [
		"node_id", "branch", "node_name", "node_type", "effect",
		"prerequisite_ids", "refundable", "specialization_path",
		"design_rationale", "design_status"
	]
	if Array(header) != expected_header:
		_load_errors.append("CSV header does not match the canonical 10-column schema.")
		file.close()
		return
	while not file.eof_reached():
		var columns := file.get_csv_line()
		if columns.size() == 1 and columns[0].is_empty():
			continue
		if columns.size() != expected_header.size():
			_load_errors.append("CSV row has %d columns; expected 10." % columns.size())
			continue
		var node := _row_to_node(columns)
		var node_id: String = node["id"]
		if node_id.is_empty():
			_load_errors.append("Catalogue contains an empty node ID.")
			continue
		if _nodes_by_id.has(node_id):
			_load_errors.append("Duplicate node ID: %s" % node_id)
			continue
		_nodes_by_id[node_id] = node
		_all_nodes.append(node)
		var branch_id: String = node["branch"]
		if not _nodes_by_branch.has(branch_id):
			_nodes_by_branch[branch_id] = []
		_nodes_by_branch[branch_id].append(node)
	file.close()
	_build_branch_indexes()


static func _row_to_node(columns: PackedStringArray) -> Dictionary:
	var prerequisites: Array[String] = []
	for raw_id in str(columns[5]).split(";"):
		var prerequisite_id := raw_id.strip_edges()
		if not prerequisite_id.is_empty():
			prerequisites.append(prerequisite_id)
	var node_type := str(columns[3])
	var kind := node_type
	if node_type == "Grand Keystone":
		kind = "Grand Keystone"
	elif node_type == "Exclusive Fork":
		kind = "Exclusive specialization"
	elif node_type == "Repeatable":
		kind = "Repeatable • diminishing"
	return {
		"id": str(columns[0]),
		"branch": str(columns[1]),
		"name": str(columns[2]),
		"node_type": node_type,
		"kind": kind,
		"effect": str(columns[4]),
		"prerequisite_ids": prerequisites,
		"refundable": str(columns[6]).to_lower() == "true",
		"specialization_path": str(columns[7]),
		"design_rationale": str(columns[8]),
		"design_status": str(columns[9])
	}


static func _build_branch_indexes() -> void:
	for branch_key in BRANCH_ORDER:
		var ui_branch: String = "hub" if branch_key == "central_hub" else branch_key
		var branch_nodes: Array = _nodes_by_branch.get(branch_key, [])
		var forks: Array[Dictionary] = []
		var keystone: Dictionary = {}
		var regular: Array[Dictionary] = []
		for node in branch_nodes:
			if node["node_type"] == "Exclusive Fork":
				forks.append(node)
			elif node["node_type"] == "Grand Keystone":
				keystone = node
			else:
				regular.append(node)
		_forks_by_branch[ui_branch] = forks
		_keystone_by_branch[ui_branch] = keystone
		if ui_branch == "hub":
			_ordered_by_branch[ui_branch] = regular
			_before_by_branch[ui_branch] = []
			continue
		var ancestors := _keystone_ancestors(keystone, branch_nodes)
		var before: Array[Dictionary] = []
		var after: Array[Dictionary] = []
		for node in regular:
			if ancestors.has(node["id"]):
				before.append(node)
			else:
				after.append(node)
		_before_by_branch[ui_branch] = _topological_sort(before)
		_ordered_by_branch[ui_branch] = _topological_sort(after)


static func _keystone_ancestors(keystone: Dictionary, branch_nodes: Array) -> Dictionary:
	var result: Dictionary = {}
	if keystone.is_empty():
		return result
	var local_ids: Dictionary = {}
	for node in branch_nodes:
		local_ids[node["id"]] = node
	var pending: Array = keystone["prerequisite_ids"].duplicate()
	while not pending.is_empty():
		var current_id: String = pending.pop_back()
		if result.has(current_id) or not local_ids.has(current_id):
			continue
		result[current_id] = true
		var current: Dictionary = local_ids[current_id]
		for prerequisite_id in current["prerequisite_ids"]:
			pending.append(prerequisite_id)
	return result


static func _topological_sort(nodes: Array[Dictionary]) -> Array[Dictionary]:
	var node_map: Dictionary = {}
	var original_order: Dictionary = {}
	for i in range(nodes.size()):
		node_map[nodes[i]["id"]] = nodes[i]
		original_order[nodes[i]["id"]] = i
	var emitted: Dictionary = {}
	var result: Array[Dictionary] = []
	while result.size() < nodes.size():
		var next_node: Dictionary = {}
		var next_index := 2147483647
		for node in nodes:
			var node_id: String = node["id"]
			if emitted.has(node_id):
				continue
			var ready := true
			for prerequisite_id in node["prerequisite_ids"]:
				if node_map.has(prerequisite_id) and not emitted.has(prerequisite_id):
					ready = false
					break
			if ready and int(original_order[node_id]) < next_index:
				next_node = node
				next_index = int(original_order[node_id])
		if next_node.is_empty():
			# Keep remaining entries visible; validation reports the cycle separately.
			for node in nodes:
				if not emitted.has(node["id"]):
					result.append(node)
			break
		emitted[next_node["id"]] = true
		result.append(next_node)
	return result


static func get_branch_ids() -> Array[String]:
	return ["hub", "tides", "tempest", "ember", "verdant"]


static func get_branch(branch_id: String) -> Dictionary:
	_ensure_loaded()
	var ui_branch := "hub" if branch_id == "central_hub" else branch_id
	if not BRANCH_PRESENTATION.has(ui_branch):
		return {}
	var result: Dictionary = BRANCH_PRESENTATION[ui_branch].duplicate(true)
	var source_branch := "central_hub" if ui_branch == "hub" else ui_branch
	var nodes: Dictionary = {}
	for node in _nodes_by_branch.get(source_branch, []):
		nodes[node["id"]] = node
	result["before"] = get_before_nodes(ui_branch).map(func(n): return n["id"])
	result["keystone"] = get_keystone(ui_branch)
	result["after"] = get_post_nodes(ui_branch).map(func(n): return n["id"])
	result["nodes"] = nodes
	result["fork"] = get_fork(ui_branch)
	return result


static func _duplicate_dictionary_array(source: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in source:
		if item is Dictionary:
			result.append(item.duplicate(true))
	return result


static func get_before_nodes(branch_id: String) -> Array[Dictionary]:
	_ensure_loaded()
	return _duplicate_dictionary_array(_before_by_branch.get(branch_id, []))


static func get_keystone(branch_id: String) -> Dictionary:
	_ensure_loaded()
	return _keystone_by_branch.get(branch_id, {}).duplicate(true)


static func get_post_nodes(branch_id: String) -> Array[Dictionary]:
	_ensure_loaded()
	return _duplicate_dictionary_array(_ordered_by_branch.get(branch_id, []))


static func get_ordered_nodes(branch_id: String) -> Array[Dictionary]:
	_ensure_loaded()
	var result: Array[Dictionary] = []
	if branch_id == "hub":
		return _duplicate_dictionary_array(_ordered_by_branch.get(branch_id, []))
	result.append_array(get_before_nodes(branch_id))
	var keystone := get_keystone(branch_id)
	if not keystone.is_empty():
		result.append(keystone)
	result.append_array(get_post_nodes(branch_id))
	return result


static func get_fork(branch_id: String) -> Array[Dictionary]:
	_ensure_loaded()
	return _duplicate_dictionary_array(_forks_by_branch.get(branch_id, []))


static func get_post_keystone_target(branch_id: String) -> int:
	if branch_id == "hub":
		return 0
	return get_post_nodes(branch_id).size() + get_fork(branch_id).size()


static func get_total_node_count(branch_id: String) -> int:
	return get_ordered_nodes(branch_id).size() + get_fork(branch_id).size()


static func get_all_nodes() -> Array[Dictionary]:
	_ensure_loaded()
	return _duplicate_dictionary_array(_all_nodes)


static func get_node(node_id: String) -> Dictionary:
	_ensure_loaded()
	return _nodes_by_id.get(node_id, {}).duplicate(true)


static func is_tbd_prerequisite(node_id: String) -> bool:
	var node := get_node(node_id)
	return node.get("prerequisite_ids", []).has(EXTERNAL_PREREQUISITE)


static func get_load_errors() -> Array[String]:
	_ensure_loaded()
	return _load_errors.duplicate()


static func validate_catalogue() -> Array[String]:
	_ensure_loaded()
	var errors := get_load_errors()
	if _all_nodes.size() != 298:
		errors.append("Expected 298 node rows; found %d." % _all_nodes.size())
	for branch_id in BRANCH_ORDER:
		var count: int = _nodes_by_branch.get(branch_id, []).size()
		if count != int(EXPECTED_BRANCH_COUNTS[branch_id]):
			errors.append("%s expected %d rows; found %d." % [branch_id, EXPECTED_BRANCH_COUNTS[branch_id], count])
	for node in _all_nodes:
		for prerequisite_id in node["prerequisite_ids"]:
			if prerequisite_id == EXTERNAL_PREREQUISITE:
				continue
			if not _nodes_by_id.has(prerequisite_id):
				errors.append("%s references missing prerequisite %s." % [node["id"], prerequisite_id])
	var cycle_errors := _find_cycle_errors()
	errors.append_array(cycle_errors)
	return errors


static func _find_cycle_errors() -> Array[String]:
	var errors: Array[String] = []
	var state: Dictionary = {}
	for node in _all_nodes:
		var node_id: String = node["id"]
		if int(state.get(node_id, 0)) == 0 and _visit_node(node_id, state):
			errors.append("Prerequisite graph contains a cycle reachable from %s." % node_id)
			break
	return errors


static func _visit_node(node_id: String, state: Dictionary) -> bool:
	state[node_id] = 1
	var node: Dictionary = _nodes_by_id[node_id]
	for prerequisite_id in node["prerequisite_ids"]:
		if not _nodes_by_id.has(prerequisite_id):
			continue
		var prerequisite_state := int(state.get(prerequisite_id, 0))
		if prerequisite_state == 1:
			return true
		if prerequisite_state == 0 and _visit_node(prerequisite_id, state):
			return true
	state[node_id] = 2
	return false
