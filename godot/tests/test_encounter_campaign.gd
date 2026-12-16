extends SceneTree

const EncounterScript = preload("res://scripts/combat/combat_encounter_session.gd")
const EncounterCatalogue = preload("res://scripts/combat/encounter_catalogue.gd")


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, label: String) -> bool:
	if not condition:
		push_error("Encounter campaign test failed: " + label)
		quit(1)
		return false
	return true


func _run() -> void:
	var definitions: Array[Dictionary] = EncounterCatalogue.get_campaign("prototype_gauntlet")
	if not _expect(definitions.size() == 3, "prototype campaign contains three encounter definitions"):
		return
	if not _expect(EncounterCatalogue.get_campaign("missing_campaign").is_empty(), "unknown campaign IDs do not silently substitute another campaign"):
		return
	if not _expect(definitions[0].get("development_fixture", false), "prototype data is clearly marked as development-only"):
		return

	var encounter = EncounterScript.new(100, "prototype_gauntlet")
	var combat = encounter.combat_engine
	if not _expect(encounter.encounter_index == 0 and combat.enemies.size() == 2, "first encounter loads its two enemies"):
		return
	if not _expect(combat.get_enemy(combat.enemies[0].enemy_id).enemy_type == "normal", "first wave starts with normal enemies"):
		return

	combat.player_hp = 73
	combat.player_shield = 12
	var defeated_ids: Array[int] = []
	for wave_index in range(definitions.size()):
		if not _expect(encounter.encounter_index == wave_index, "campaign advances to the expected encounter index"):
			return
		if not _expect(not combat.run_over, "intermediate waves do not end the run"):
			return
		var expected_enemies: Array = definitions[wave_index].get("enemies", [])
		if not _expect(combat.enemies.size() == expected_enemies.size(), "loaded formation matches encounter definition"):
			return
		for enemy in combat.enemies.duplicate():
			defeated_ids.append(enemy.enemy_id)
			combat.damage_enemy(enemy.enemy_id, 9999)
		if wave_index < definitions.size() - 1:
			if not _expect(encounter.encounter_index == wave_index + 1, "defeating a formation automatically loads the next encounter"):
				return
			if not _expect(combat.player_hp == 73 and combat.player_shield == 12, "player HP and shield persist between waves"):
				return
		else:
			if not _expect(combat.run_over and combat.victory, "defeating the final boss completes the campaign as victory"):
				return

	if not _expect(defeated_ids.size() == 6, "all six prototype enemies were defeated"):
		return
	if not _expect(combat.player_hp == 73, "campaign victory preserves remaining player HP"):
		return

	print("Tertistopia encounter campaign checks passed.")
	quit(0)
