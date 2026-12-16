extends RefCounted
class_name EncounterCatalogue

# Prototype-only campaign fixtures used to validate encounter loading and
# progression. HP and attack values are not production balance decisions.
static func get_campaign(campaign_id: String) -> Array[Dictionary]:
	if campaign_id != "prototype_gauntlet":
		var empty_campaign: Array[Dictionary] = []
		return empty_campaign

	return [
		{
			"id": "training_yard",
			"title": "Training Yard",
			"description": "Two basic enemies. Learn the settlement rhythm.",
			"development_fixture": true,
			"enemies": [
				{"name": "Yard Wisp", "type": "normal", "hp": 80, "attack": 6},
				{"name": "Stone Trainee", "type": "normal", "hp": 100, "attack": 7},
			],
		},
		{
			"id": "elite_outpost",
			"title": "Elite Outpost",
			"description": "An elite guards the outpost with a normal unit.",
			"development_fixture": true,
			"enemies": [
				{"name": "Outpost Guard", "type": "normal", "hp": 100, "attack": 7},
				{"name": "Elite Warden", "type": "elite", "hp": 160, "attack": 10},
			],
		},
		{
			"id": "boss_gate",
			"title": "Boss Gate",
			"description": "A mini-boss and a boss stand between you and victory.",
			"development_fixture": true,
			"enemies": [
				{"name": "Gate Champion", "type": "mini_boss", "hp": 220, "attack": 12},
				{"name": "Gate Sovereign", "type": "boss", "hp": 320, "attack": 15},
			],
		},
	]
