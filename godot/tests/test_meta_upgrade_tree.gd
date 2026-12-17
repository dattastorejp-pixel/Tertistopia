extends SceneTree

const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check(Catalogue.get_branch_ids().size() == 5, "Hub plus four branches are present")
	_check(Catalogue.get_ordered_nodes("hub").size() == 8, "Central Hub has eight upgrades")
	_check_branch("tides", 2, "tidal_core", 5)
	_check_branch("tempest", 2, "storm_heart", 5)
	_check_branch("ember", 3, "ember_soul", 6)
	_check_branch("verdant", 4, "verdant_bloom", 7)
	_check(Catalogue.get_fork("tides").size() == 2, "Tides has two exclusive choices")
	_check(Catalogue.get_fork("tempest").size() == 2, "Tempest has two exclusive choices")
	_check(Catalogue.get_fork("ember").size() == 2, "Ember has two exclusive choices")
	_check(Catalogue.get_fork("verdant").size() == 2, "Verdant has two exclusive choices")
	_check(Catalogue.get_branch("unknown").is_empty(), "Unknown branch returns empty data")

	var screen = load("res://scenes/meta_upgrade_shell.tscn").instantiate()
	_check(screen != null, "Meta Upgrade scene instantiates")
	if screen != null:
		root.add_child(screen)
		await process_frame
		_check(screen.get_node_or_null("Background") == null, "Screen builds its interface dynamically")
		screen.queue_free()

	if failures.is_empty():
		print("META UPGRADE TREE TESTS: PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_branch(branch_id: String, prerequisite_count: int, keystone_id: String, expected_nodes: int) -> void:
	var branch := Catalogue.get_branch(branch_id)
	var ordered := Catalogue.get_ordered_nodes(branch_id)
	_check(branch.get("before", []).size() == prerequisite_count, "%s has %d pre-keystone nodes" % [branch_id, prerequisite_count])
	_check(branch.get("keystone", {}).get("id", "") == keystone_id, "%s has the correct Grand Keystone" % branch_id)
	_check(ordered.size() == expected_nodes, "%s has the expected linear progression nodes" % branch_id)
	_check(Catalogue.get_fork(branch_id).size() == 2, "%s has two specialization choices" % branch_id)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append("FAIL: " + message)
