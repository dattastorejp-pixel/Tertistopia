extends SceneTree

const CombatScript = preload("res://scripts/combat/combat_engine.gd")
const EncounterScript = preload("res://scripts/combat/combat_encounter_session.gd")


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, label: String) -> bool:
	if not condition:
		push_error("Reaction combat test failed: " + label)
		quit(1)
		return false
	return true


func _reaction(key: String, pieces: int) -> Dictionary:
	return {
		"reaction_key": key,
		"piece_count": pieces,
	}


func _run() -> void:
	var combat = CombatScript.new(100)
	var first_id: int = combat.add_enemy("Front", "normal", 100, 8)
	var second_id: int = combat.add_enemy("Rear", "normal", 100, 8)

	# Pair damage: floor(10 * 1.0 * 1.10 * 1.15) = 12.
	var pair_result: Dictionary = combat.resolve_reaction_event(_reaction("Fire+Water", 2))
	if not _expect(pair_result["resolved"] and pair_result["damage"] == 12, "pair damage follows approved formula and floors once"):
		return
	if not _expect(combat.get_enemy(first_id).hp == 88 and combat.get_enemy(second_id).hp == 100, "single-target reaction hits leftmost enemy only"):
		return

	# Triple damage and attack bonus use the same formula.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Front", "normal", 100, 8)
	var triple_result: Dictionary = combat.resolve_reaction_event(_reaction("Water+Water+Water", 3), 20.0)
	# floor(15 * 1.2 * 1.15 * 1.25) = 25.
	if not _expect(triple_result["damage"] == 25, "triple damage includes attack bonus and triple factor"):
		return

	# AoE damage hits every living enemy for the same amount.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Front", "normal", 100, 8)
	second_id = combat.add_enemy("Rear", "normal", 100, 8)
	var aoe_result: Dictionary = combat.resolve_reaction_event(_reaction("Water+Water+Water", 3))
	if not _expect(aoe_result["damage"] == 21, "triple AoE damage calculation"):
		return
	if not _expect(combat.get_enemy(first_id).hp == 79 and combat.get_enemy(second_id).hp == 79, "AoE applies equal damage to all enemies"):
		return

	# Death removes the front enemy; the next single-target reaction retargets.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Front", "normal", 10, 8)
	second_id = combat.add_enemy("Rear", "normal", 100, 8)
	combat.resolve_reaction_event(_reaction("Fire+Water", 2))
	if not _expect(combat.get_enemy(first_id) == null and combat.get_enemy(second_id).hp == 100, "first reaction defeats the leftmost enemy"):
		return
	var retarget_result: Dictionary = combat.resolve_reaction_event(_reaction("Fire+Water", 2))
	if not _expect(retarget_result["target_ids"][0] == second_id and combat.get_enemy(second_id).hp == 88, "next reaction retargets the new leftmost enemy"):
		return

	# Status is not applied to an enemy defeated by the triggering reaction.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Fragile", "normal", 5, 8)
	var defeated_result: Dictionary = combat.resolve_reaction_event(_reaction("Fire+Water", 2))
	if not _expect(combat.get_enemy(first_id) == null, "fragile enemy is defeated"):
		return
	if not _expect(defeated_result["surviving_target_ids"].is_empty() and defeated_result["effect_target_ids"].is_empty(), "status is not applied after reaction damage defeats its target"):
		return
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Survivor", "normal", 100, 8)
	var burn_result: Dictionary = combat.resolve_reaction_event(_reaction("Fire+Water", 2))
	if not _expect(burn_result["effect_target_ids"] == [first_id] and combat.get_enemy(first_id).burn_remaining_settlements == 2, "Burn applies to a surviving reaction target"):
		return
	if not _expect(combat.get_enemy(first_id).burn_damage == 2, "Burn tick is twenty percent of final reaction damage"):
		return

	# Burn refreshes for two future settlements and keeps the stronger tick.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Burning", "normal", 100, 0)
	combat.apply_burn(first_id, 4)
	combat.on_piece_settled() # Current triggering settlement: no tick.
	if not _expect(combat.get_enemy(first_id).hp == 100, "new Burn does not tick on its triggering settlement"):
		return
	combat.on_piece_settled()
	if not _expect(combat.get_enemy(first_id).hp == 96, "Burn ticks on the first subsequent settlement"):
		return
	combat.apply_burn(first_id, 2)
	if not _expect(combat.get_enemy(first_id).burn_damage == 4 and combat.get_enemy(first_id).burn_remaining_settlements == 2, "Burn refresh keeps higher damage and resets duration"):
		return
	combat.on_piece_settled() # Reapplication settlement is skipped.
	combat.on_piece_settled()
	combat.on_piece_settled()
	if not _expect(combat.get_enemy(first_id).hp == 88, "refreshed Burn deals two further ticks"):
		return

	# Healing and shield catalogue support effects apply.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Target", "normal", 200, 8)
	combat.player_hp = 50
	var heal_result: Dictionary = combat.resolve_reaction_event(_reaction("Heal+Water", 2))
	if not _expect(heal_result["healing_percent"] == 10.0 and combat.player_hp == 60, "pair healing restores ten percent max HP"):
		return
	combat.player_hp = 50
	var shield_result: Dictionary = combat.resolve_reaction_event(_reaction("Earth+Heal", 2))
	if not _expect(shield_result["shield_percent"] == 20.0 and combat.player_shield == 20, "Living Fortress grants a twenty percent shield"):
		return

	# AoE status can affect every survivor; named catalogue exceptions affect leftmost only.
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Front", "normal", 200, 8)
	second_id = combat.add_enemy("Rear", "normal", 200, 8)
	var status_aoe: Dictionary = combat.resolve_reaction_event(_reaction("Chaos+Wind", 2))
	if not _expect(status_aoe["effect_target_ids"].size() == 2, "ordinary AoE statuses affect all survivors"):
		return
	combat = CombatScript.new(100)
	first_id = combat.add_enemy("Front", "normal", 200, 8)
	second_id = combat.add_enemy("Rear", "normal", 200, 8)
	var restricted_aoe: Dictionary = combat.resolve_reaction_event(_reaction("Electric+Heal", 2))
	if not _expect(restricted_aoe["effect_target_ids"].size() == 1 and restricted_aoe["effect_target_ids"][0] == first_id, "AoE secondary effect is restricted to leftmost survivor when specified"):
		return

	# The encounter coordinator connects real Tetris session signals to combat.
	var encounter = EncounterScript.new(100)
	var encounter_enemy_id: int = encounter.combat_engine.add_enemy("Encounter", "normal", 100, 8)
	encounter.attack_bonus_percent = 50.0
	encounter.tetris_session.reactions_resolved.emit([_reaction("Fire+Water", 2)])
	if not _expect(encounter.combat_engine.get_enemy(encounter_enemy_id).hp == 82, "encounter forwards reaction events and attack bonus to combat"):
		return
	encounter.tetris_session.piece_locked.emit("I", 0)
	if not _expect(encounter.combat_engine.get_enemy(encounter_enemy_id).attack_counter == 4, "piece lock advances enemy settlement after reaction processing"):
		return

	# A wave must not advance halfway through one piece's reaction batch.
	# The second reaction must not hit the newly loaded wave, and the new
	# enemies must retain their full initial attack counters on arrival.
	var campaign_encounter = EncounterScript.new(100, "prototype_gauntlet")
	var campaign_combat = campaign_encounter.combat_engine
	var first_wave_enemy_id: int = campaign_combat.enemies[0].enemy_id
	campaign_combat.damage_enemy(first_wave_enemy_id, 9999)
	var last_wave_enemy_id: int = campaign_combat.get_leftmost_enemy_id()
	campaign_combat.get_enemy(last_wave_enemy_id).hp = 1
	campaign_encounter.tetris_session.reactions_resolved.emit([
		_reaction("Fire+Water", 2),
		_reaction("Water+Water+Water", 3),
	])
	if not _expect(campaign_encounter.encounter_index == 0 and campaign_combat.enemies.is_empty(), "wave transition waits until the full reaction batch finishes"):
		return
	campaign_encounter.tetris_session.piece_locked.emit("I", 0)
	if not _expect(campaign_encounter.encounter_index == 1, "next wave loads after settlement completes"):
		return
	for new_enemy in campaign_combat.enemies:
		if not _expect(new_enemy.hp == new_enemy.max_hp, "later reactions in the same batch cannot damage the next wave"):
			return
		if not _expect(new_enemy.attack_counter == new_enemy.attack_interval, "new wave attack counters do not advance on the clearing piece"):
			return

	print("Tertistopia reaction-to-combat checks passed.")
	quit(0)
