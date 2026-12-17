extends SceneTree

const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check(Catalogue.get_load_errors().is_empty(), "Canonical CSV loads without parse errors")
	_check(Catalogue.get_all_nodes().size() == 298, "Canonical catalogue contains 298 nodes")
	_check(Catalogue.validate_catalogue().is_empty(), "All internal prerequisites resolve and graph is acyclic")
	_check(Catalogue.get_branch_ids().size() == 5, "Hub plus four branches are present")
	_check_branch("hub", 51)
	_check_branch("tides", 57)
	_check_branch("tempest", 57)
	_check_branch("ember", 64)
	_check_branch("verdant", 69)

	var all_ids: Dictionary = {}
	for node in Catalogue.get_all_nodes():
		var node_id := str(node.get("id", ""))
		_check(not node_id.is_empty(), "Every node has a stable ID")
		_check(not all_ids.has(node_id), "Node ID %s is unique" % node_id)
		all_ids[node_id] = true
		var design_status := str(node.get("design_status", ""))
		_check(
			["approved_original", "approved_expansion", "approved_existing", "approved", "proposed", "provisional"].has(design_status),
			"%s has a recognized design status" % node_id
		)
	_check(all_ids.size() == 298, "All 298 IDs are unique")
	_check(Catalogue.get_node("guardian_s_resolve").get("name", "") == "Guardian's Resolve", "Corrected Central Hub prerequisite ID is loaded")
	_check(Catalogue.get_node("prospector_s_eye").get("name", "") == "Prospector's Eye", "Corrected Prospector prerequisite ID is loaded")
	_check(Catalogue.get_node("artisan_s_touch").get("name", "") == "Artisan's Touch", "Corrected Artisan prerequisite ID is loaded")
	_check(Catalogue.get_node("organizer_s_trick").get("name", "") == "Organizer's Trick", "Corrected Organizer prerequisite ID is loaded")
	_check(Catalogue.get_node("iron_constitution").get("prerequisite_ids", []).has("guardian_s_resolve"), "Iron Constitution links to Guardian's Resolve")
	_check(Catalogue.get_node("battle_loot").get("prerequisite_ids", []).has("prospector_s_eye"), "Battle Loot links to Prospector's Eye")
	_check(Catalogue.get_node("treasure_affinity").get("prerequisite_ids", []).has("artisan_s_touch"), "Treasure Affinity links to Artisan's Touch")
	_check(Catalogue.get_node("sack_extension").get("prerequisite_ids", []).has("organizer_s_trick"), "Sack Extension links to Organizer's Trick")
	_check(Catalogue.get_node("expedition_gear").get("prerequisite_ids", []).has("organizer_s_trick"), "Expedition Gear links to Organizer's Trick")

	var external_roots := ["tidal_resilience", "tidal_ward", "ember_grasp", "green_thumb"]
	for node_id in external_roots:
		_check(Catalogue.get_node(node_id).get("prerequisite_ids", []).has("TBD (Central Hub)"), "%s retains its explicitly unresolved external Hub prerequisite" % node_id)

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
		print("META UPGRADE CATALOGUE TESTS: PASS — 298 CANONICAL NODES")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_branch(branch_id: String, expected_total: int) -> void:
	var branch := Catalogue.get_branch(branch_id)
	var ordered := Catalogue.get_ordered_nodes(branch_id)
	var fork := Catalogue.get_fork(branch_id)
	_check(not branch.is_empty(), "%s branch metadata is available" % branch_id)
	_check(ordered.size() + fork.size() == expected_total, "%s has %d total nodes" % [branch_id, expected_total])
	_check(Catalogue.get_total_node_count(branch_id) == expected_total, "%s total count API is accurate" % branch_id)
	if branch_id != "hub":
		_check(branch.get("keystone", {}).get("node_type", "") == "Grand Keystone", "%s has one Grand Keystone" % branch_id)
		_check(fork.size() == 2, "%s has two exclusive fork choices" % branch_id)
		_check(Catalogue.get_post_keystone_target(branch_id) == expected_total - branch.get("before", []).size() - 1, "%s post-keystone count includes its forks" % branch_id)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append("FAIL: " + message)
