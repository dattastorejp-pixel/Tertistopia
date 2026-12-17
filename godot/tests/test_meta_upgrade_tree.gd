extends SceneTree

const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check(Catalogue.get_branch_ids().size() == 5, "Hub plus four branches are present")
	_check(Catalogue.get_ordered_nodes("hub").size() == 44, "Central Hub contains 44 node positions")
	_check(Catalogue.get_total_node_count("hub") == 44, "Central Hub total count is 44")
	_check_branch("tides", 2, "tidal_core", 54, 57)
	_check_branch("tempest", 2, "storm_heart", 54, 57)
	_check_branch("ember", 3, "ember_soul", 60, 64)
	_check_branch("verdant", 4, "verdant_bloom", 64, 69)

	var all_ids: Dictionary = {}
	var total := 0
	for branch_id in Catalogue.get_branch_ids():
		var nodes: Array[Dictionary] = Catalogue.get_ordered_nodes(branch_id)
		var forks: Array[Dictionary] = Catalogue.get_fork(branch_id)
		for node in nodes + forks:
			var node_id := str(node.get("id", ""))
			_check(not node_id.is_empty(), "%s node has a stable ID" % branch_id)
			_check(not all_ids.has(node_id), "Node ID %s is unique across the full tree" % node_id)
			all_ids[node_id] = true
		total += nodes.size() + forks.size()
	_check(total == 291, "Full tree contains 291 unique node positions")
	_check(Catalogue.get_total_node_count("unknown") == 0, "Unknown branch has no node count")
	_check(Catalogue.get_ordered_nodes("unknown").is_empty(), "Unknown branch returns no nodes")

	var screen = load("res://scenes/meta_upgrade_shell.tscn").instantiate()
	_check(screen != null, "Meta Upgrade scene instantiates")
	if screen != null:
		root.add_child(screen)
		await process_frame
		_check(screen.get_child_count() >= 2, "Screen builds its background and interface containers")
		screen.queue_free()

	if failures.is_empty():
		print("META UPGRADE TREE TESTS: PASS — 291 NODE POSITIONS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_branch(branch_id: String, prerequisite_count: int, keystone_id: String, post_keystone_count: int, total_count: int) -> void:
	var branch := Catalogue.get_branch(branch_id)
	var ordered := Catalogue.get_ordered_nodes(branch_id)
	var fork := Catalogue.get_fork(branch_id)
	_check(branch.get("before", []).size() == prerequisite_count, "%s has %d pre-keystone nodes" % [branch_id, prerequisite_count])
	_check(branch.get("keystone", {}).get("id", "") == keystone_id, "%s has the correct Grand Keystone" % branch_id)
	_check(Catalogue.get_post_keystone_target(branch_id) == post_keystone_count, "%s has the approved post-keystone target" % branch_id)
	_check(ordered.size() + fork.size() == total_count, "%s contains %d total node positions including its fork" % [branch_id, total_count])
	_check(fork.size() == 2, "%s has two specialization choices included in its post-keystone target" % branch_id)
	_check(ordered.size() - prerequisite_count - 1 + fork.size() == post_keystone_count, "%s post-keystone count includes its fork" % branch_id)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append("FAIL: " + message)
