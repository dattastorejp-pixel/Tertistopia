extends RefCounted
class_name MetaUpgradeCatalogue

# The approved large-tree targets from Handoff.md §34.6.
# The 54/54/60/64 figures are POST-KEYSTONE counts and INCLUDE each
# branch's two exclusive specialization choices.
const HUB_NODE_TARGET := 44
const POST_KEYSTONE_TARGETS := {
	"tides": 54,
	"tempest": 54,
	"ember": 60,
	"verdant": 64
}
const PENDING_EFFECT := "Reserved tree position. Name, effect, and cost are awaiting design approval. This node has no gameplay effect assigned."

const BRANCHES := {
	"hub": {
		"title": "CENTRAL AETHER CORE",
		"subtitle": "Core enhancements available across every run.",
		"theme": "CORE",
		"color": Color("#C9A7FF"),
		"nodes": [
			{"id":"soul_vessel","name":"Soul Vessel","kind":"One-time","effect":"+50 Max HP (all runs)."},
			{"id":"sturdy_frame","name":"Sturdy Frame","kind":"One-time","effect":"+10% incoming damage reduction."},
			{"id":"artisans_touch","name":"Artisan's Touch","kind":"One-time","effect":"+20% permanent-currency gain from all sources."},
			{"id":"runners_breath","name":"Runner's Breath","kind":"One-time","effect":"-10% base falling speed."},
			{"id":"second_wind","name":"Second Wind","kind":"One-time","effect":"Revive once per run at 50% HP."},
			{"id":"wealth_seeds","name":"Wealth Seeds","kind":"One-time","effect":"+10% starting run gold."},
			{"id":"packing_prowess","name":"Packing Prowess","kind":"One-time","effect":"+3 Relic backpack slots."},
			{"id":"gear_vault","name":"Gear Vault","kind":"One-time","effect":"+3 Tetris Equipment backpack slots."}
		]
	},
	"tides": {
		"title":"TIDES","subtitle":"Water and earth • Defense and survival","theme":"SURVIVAL",
		"color":Color("#55BDEB"), "keystone":{"id":"tidal_core","name":"Tidal Core","effect":"+25 Max HP and +15% damage reduction."},
		"before":["tidal_resilience","tidal_ward"],"after":["fortify"],
		"nodes":{
			"tidal_resilience":{"name":"Tidal Resilience","kind":"Single","effect":"+20 Max HP."},
			"tidal_ward":{"name":"Tidal Ward","kind":"Single","effect":"+5% damage reduction."},
			"fortify":{"name":"Fortify","kind":"Repeatable • diminishing","effect":"+3% damage reduction per level, with diminishing returns."}
		},
		"fork":[
			{"id":"basalt_bulwark","name":"Basalt Bulwark","kind":"Exclusive specialization","effect":"+15% damage reduction. Locks Living Spring and its dependent path."},
			{"id":"living_spring","name":"Living Spring","kind":"Exclusive specialization","effect":"Heal 10 HP at the start of each battle. Locks Basalt Bulwark and its dependent path."}
		]
	},
	"tempest": {
		"title":"TEMPEST","subtitle":"Wind and electric • Speed and action loop","theme":"MOMENTUM",
		"color":Color("#8FD58B"), "keystone":{"id":"storm_heart","name":"Storm Heart","effect":"-15% base falling speed and +10% line-clear damage."},
		"before":["swift_flow","quick_hands"],"after":["gale"],
		"nodes":{
			"swift_flow":{"name":"Swift Flow","kind":"Single","effect":"-5% falling speed."},
			"quick_hands":{"name":"Quick Hands","kind":"Single","effect":"Line clears resolve 8% faster."},
			"gale":{"name":"Gale","kind":"Repeatable • diminishing","effect":"-3% falling speed per level, with diminishing returns."}
		},
		"fork":[
			{"id":"storm_surge","name":"Storm Surge","kind":"Exclusive specialization","effect":"Line clears grant +5% damage for 10 seconds (stacking). Locks Chrono Coil and its dependent path."},
			{"id":"chrono_coil","name":"Chrono Coil","kind":"Exclusive specialization","effect":"-20% falling speed while no enemy has an active attack counter. Locks Storm Surge and its dependent path."}
		]
	},
	"ember": {
		"title":"EMBER","subtitle":"Fire and chaos • Offense and reactions","theme":"DESTRUCTION",
		"color":Color("#F08A62"), "keystone":{"id":"ember_soul","name":"Ember Soul","effect":"+30% reaction damage and +20% line-clear damage."},
		"before":["ember_grasp","firelight","conflagration"],"after":["inferno"],
		"nodes":{
			"ember_grasp":{"name":"Ember Grasp","kind":"Single","effect":"+10% reaction damage."},
			"firelight":{"name":"Firelight","kind":"Single","effect":"+10% reaction damage and +5% critical-hit chance."},
			"conflagration":{"name":"Conflagration","kind":"Single","effect":"+10% line-clear damage."},
			"inferno":{"name":"Inferno","kind":"Repeatable • diminishing","effect":"+6% reaction damage per level, with diminishing returns."}
		},
		"fork":[
			{"id":"inferno_focus","name":"Inferno Focus","kind":"Exclusive specialization","effect":"+25% reaction damage. Locks Spark Discipline and its dependent path."},
			{"id":"spark_discipline","name":"Spark Discipline","kind":"Exclusive specialization","effect":"+15% critical-hit chance. Locks Inferno Focus and its dependent path."}
		]
	},
	"verdant": {
		"title":"VERDANT","subtitle":"Healing and economy • Long-term growth","theme":"ABUNDANCE",
		"color":Color("#B6D879"), "keystone":{"id":"verdant_bloom","name":"Verdant Bloom","effect":"+20% permanent-currency gain, +15% run gold, and heal 15 HP per node cleared."},
		"before":["green_thumb","growth_spiral","bountiful","lifewell"],"after":["harvest"],
		"nodes":{
			"green_thumb":{"name":"Green Thumb","kind":"Single","effect":"+5% permanent-currency gain."},
			"growth_spiral":{"name":"Growth Spiral","kind":"Single","effect":"+5% permanent-currency gain."},
			"bountiful":{"name":"Bountiful","kind":"Single","effect":"+5% run gold."},
			"lifewell":{"name":"Lifewell","kind":"Single","effect":"Heal 8 HP per node cleared."},
			"harvest":{"name":"Harvest","kind":"Repeatable • diminishing","effect":"+4% run gold per level, with diminishing returns."}
		},
		"fork":[
			{"id":"golden_harvest","name":"Golden Harvest","kind":"Exclusive specialization","effect":"+15% permanent-currency gain. Locks Eternal Roots and its dependent path."},
			{"id":"eternal_roots","name":"Eternal Roots","kind":"Exclusive specialization","effect":"Heal 20 HP per node cleared. Locks Golden Harvest and its dependent path."}
		]
	}
}

static func get_branch_ids() -> Array[String]:
	return ["hub", "tides", "tempest", "ember", "verdant"]

static func get_branch(branch_id: String) -> Dictionary:
	return BRANCHES.get(branch_id, {}).duplicate(true)

static func get_post_keystone_target(branch_id: String) -> int:
	return int(POST_KEYSTONE_TARGETS.get(branch_id, 0))

static func get_total_node_count(branch_id: String) -> int:
	if branch_id == "hub":
		return HUB_NODE_TARGET
	var branch: Dictionary = BRANCHES.get(branch_id, {})
	if branch.is_empty():
		return 0
	return branch.get("before", []).size() + 1 + get_post_keystone_target(branch_id)

static func get_ordered_nodes(branch_id: String) -> Array[Dictionary]:
	var branch: Dictionary = BRANCHES.get(branch_id, {})
	var result: Array[Dictionary] = []
	if branch.is_empty():
		return result

	if branch_id == "hub":
		for hub_node in branch.get("nodes", []):
			result.append(hub_node.duplicate(true))
		for index in range(result.size(), HUB_NODE_TARGET):
			var number := index + 1
			result.append({
				"id": "core_reserved_%02d" % number,
				"name": "Core Node %02d" % number,
				"kind": "Design pending",
				"effect": PENDING_EFFECT
			})
		return result

	for node_id in branch.get("before", []):
		var node: Dictionary = branch["nodes"][node_id].duplicate(true)
		node["id"] = node_id
		result.append(node)

	var keystone: Dictionary = branch["keystone"].duplicate(true)
	keystone["kind"] = "Grand Keystone"
	result.append(keystone)

	for node_id in branch.get("after", []):
		var node: Dictionary = branch["nodes"][node_id].duplicate(true)
		node["id"] = node_id
		result.append(node)

	# Fill the approved post-keystone size without inventing effects.
	# Fork choices are displayed separately and count toward the target.
	var fork_count := branch.get("fork", []).size()
	var mainline_post_count := maxi(0, get_post_keystone_target(branch_id) - fork_count)
	var existing_post_count := branch.get("after", []).size()
	for index in range(existing_post_count, mainline_post_count):
		var number := index + 1
		result.append({
			"id": "%s_reserved_%02d" % [branch_id, number],
			"name": "%s Node %02d" % [branch_id.capitalize(), number],
			"kind": "Design pending",
			"effect": PENDING_EFFECT
		})
	return result

static func get_fork(branch_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node in BRANCHES.get(branch_id, {}).get("fork", []):
		result.append(node.duplicate(true))
	return result
