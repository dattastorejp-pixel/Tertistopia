extends SceneTree

const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")
const TreeLayout = preload("res://scripts/meta_upgrade/meta_upgrade_tree_layout.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check(Catalogue.get_load_errors().is_empty(), "Canonical CSV loads without parse errors")
	_check(Catalogue.get_all_nodes().size() == 298, "Canonical catalogue contains 298 nodes")
	_check(Catalogue.validate_catalogue().is_empty(), "All internal prerequisites resolve and graph is acyclic")
	_check(Catalogue.get_branch_ids().size() == 5, "Hub plus four branches are present")

	var all_nodes := Catalogue.get_all_nodes()
	var layout: Dictionary = TreeLayout.build_layout(all_nodes)
	_check(layout.get("errors", []).is_empty(), "Deterministic layout accepts the canonical prerequisite graph")
	_check(layout.get("positions", {}).size() == 298, "Layout assigns a position to every catalogue node")
	_check(layout.get("edges", []).size() == 322, "Layout emits exactly the 322 resolved prerequisite edges")
	_check(layout.get("tbd_nodes", []).size() == 4, "Layout identifies exactly four unresolved Hub links")
	var exact_tbd_ids := ["tidal_resilience", "tidal_ward", "ember_grasp", "green_thumb"]
	var exact_tbd_match := true
	for tbd_id in exact_tbd_ids:
		if not layout.tbd_nodes.has(tbd_id):
			exact_tbd_match = false
	_check(exact_tbd_match, "Only the four authoritative TBD nodes receive unresolved-link treatment")

	var hub_roots: Array[String] = []
	var hub_affinity_roots := 0
	for node in all_nodes:
		if str(node.get("branch", "")) != "central_hub":
			continue
		var resolved_prerequisites: Array = []
		for prerequisite_id in node.get("prerequisite_ids", []):
			if str(prerequisite_id) != "TBD (Central Hub)":
				resolved_prerequisites.append(prerequisite_id)
		if resolved_prerequisites.is_empty():
			hub_roots.append(str(node.get("id", "")))
			if str(node.get("node_type", "")) == "Repeatable":
				hub_affinity_roots += 1
	_check(hub_roots.size() == 15, "Central Hub contains exactly 15 independent roots")
	_check(hub_affinity_roots == 7, "Seven isolated Affinity repeatables are included among the 15 Hub roots")
	_check(hub_roots.size() - hub_affinity_roots == 8, "Central Hub has eight other independent roots")

	for node in all_nodes:
		var node_id := str(node.get("id", ""))
		var node_branch := str(node.get("branch", ""))
		_check(layout.positions.has(node_id), "%s has a deterministic map position" % node_id)
		for prerequisite_value in node.get("prerequisite_ids", []):
			var prerequisite_id := str(prerequisite_value)
			if prerequisite_id == "TBD (Central Hub)":
				continue
			var prerequisite := Catalogue.get_node(prerequisite_id)
			_check(
				str(prerequisite.get("branch", "")) == node_branch,
				"%s has no cross-branch prerequisite edge" % node_id
			)
			_check(
				int(layout.depths.get(node_id, 0)) > int(layout.depths.get(prerequisite_id, -1)),
				"%s is deeper than every resolved prerequisite" % node_id
			)
			_check(
				Vector2(layout.positions[node_id]).length() > Vector2(layout.positions[prerequisite_id]).length(),
				"%s is placed radially beyond its prerequisite" % node_id
			)

	for root_id in ["swift_flow", "quick_hands"]:
		_check(not Catalogue.is_tbd_prerequisite(root_id), "%s is an independent Tempest root, not TBD" % root_id)
		_check(Catalogue.get_node(root_id).get("prerequisite_ids", []).is_empty(), "%s has no upstream prerequisite" % root_id)

	var expected_depths := {
		"central_hub": 6,
		"tides": 15,
		"tempest": 16,
		"ember": 28,
		"verdant": 22
	}
	for branch_id in expected_depths:
		var branch_max_depth := 0
		for node in all_nodes:
			if str(node.get("branch", "")) == branch_id:
				branch_max_depth = maxi(branch_max_depth, int(layout.depths.get(str(node.get("id", "")), 0)))
		_check(
			branch_max_depth == int(expected_depths[branch_id]),
			"%s preserves the expected prerequisite depth" % branch_id
		)

	var fork_pairs := [
		["basalt_bulwark", "living_spring", -3.0 * PI / 4.0],
		["storm_surge", "chrono_coil", -PI / 4.0],
		["inferno_focus", "spark_discipline", PI / 4.0],
		["golden_harvest", "eternal_roots", 3.0 * PI / 4.0]
	]
	for pair in fork_pairs:
		var fork_angles: Array[float] = []
		for fork_id in [str(pair[0]), str(pair[1])]:
			var fork_position: Vector2 = layout.positions[fork_id]
			fork_angles.append(wrapf(fork_position.angle() - float(pair[2]), -PI, PI))
		fork_angles.sort()
		_check(
			is_equal_approx(fork_angles[0], -12.0 * PI / 180.0)
			and is_equal_approx(fork_angles[1], 12.0 * PI / 180.0),
			"%s and %s remain mirrored around their branch axis" % [pair[0], pair[1]]
		)

	var minimum_glyph_gap := INF
	for i in range(all_nodes.size()):
		var first_node: Dictionary = all_nodes[i]
		var first_id := str(first_node.get("id", ""))
		var first_position: Vector2 = layout.positions[first_id]
		for j in range(i + 1, all_nodes.size()):
			var second_node: Dictionary = all_nodes[j]
			var second_id := str(second_node.get("id", ""))
			var second_position: Vector2 = layout.positions[second_id]
			var gap := first_position.distance_to(second_position) - _node_visual_radius(first_node) - _node_visual_radius(second_node)
			minimum_glyph_gap = minf(minimum_glyph_gap, gap)
	_check(minimum_glyph_gap >= 3.0, "No node glyphs overlap; at least 3 layout units of visual clearance remain")

	var repeated_layout: Dictionary = TreeLayout.build_layout(all_nodes)
	for node in all_nodes:
		var node_id := str(node.get("id", ""))
		_check(
			layout.positions[node_id].is_equal_approx(repeated_layout.positions[node_id]),
			"%s receives the same position on repeated layout runs" % node_id
		)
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

	var screen_scene := load("res://scenes/meta_upgrade_shell.tscn") as PackedScene
	_check(screen_scene != null, "Meta Upgrade scene resource loads")
	var screen: Control = null
	if screen_scene != null:
		screen = screen_scene.instantiate() as Control
	_check(screen != null, "Meta Upgrade scene instantiates")
	if screen != null:
		root.add_child(screen)
		await process_frame
		_check(screen.get_child_count() >= 2, "Screen builds its background and interface containers")
		var canvas = screen.get("tree_canvas")
		_check(canvas is Control, "Screen successfully creates the native tree canvas")
		_check(screen.get("detail_title") is Label, "Screen builds the node details title")
		_check(screen.get("detail_effect") is Label, "Screen builds the node details effect panel")
		_check(screen.get("tree_diagnostic") is Label, "Screen builds the parent-level tree diagnostic")
		await process_frame
		if canvas is Control and canvas.has_method("get_runtime_diagnostics"):
			var runtime = canvas.call("get_runtime_diagnostics")
			_check(int(runtime.get("catalogue", 0)) == 298, "Screen passes all 298 nodes into the canvas")
			_check(int(runtime.get("positions", 0)) == 298, "Screen canvas lays out all 298 nodes")
			var canvas_size := Vector2(runtime.get("canvas_size", Vector2.ZERO))
			_check(canvas_size.x > 0.0 and canvas_size.y > 0.0, "Screen gives the tree canvas a non-zero viewport")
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

func _node_visual_radius(node: Dictionary) -> float:
	match str(node.get("node_type", "")):
		"Grand Keystone":
			return 19.0
		"Exclusive Fork":
			return 16.0
		"Repeatable":
			return 13.0
		_:
			return 10.0


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append("FAIL: " + message)
