extends SceneTree

const CombatScript = preload("res://scripts/combat/combat_engine.gd")


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, label: String) -> bool:
	if not condition:
		push_error("Combat foundation test failed: " + label)
		quit(1)
		return false
	return true


func _run() -> void:
	var combat = CombatScript.new(100)

	# Formation is deterministic: Normal -> Elite -> Mini-boss -> Boss.
	var boss_id: int = combat.add_enemy("Boss", "boss", 300, 20)
	var elite_id: int = combat.add_enemy("Elite", "elite", 120, 12)
	var normal_id: int = combat.add_enemy("Normal", "normal", 80, 8)
	var mini_id: int = combat.add_enemy("Mini", "mini_boss", 180, 15)
	if not _expect(combat.get_leftmost_enemy_id() == normal_id, "normal enemy is leftmost"):
		return
	if not _expect(combat.enemies[1].enemy_id == elite_id, "elite follows normal"):
		return
	if not _expect(combat.enemies[2].enemy_id == mini_id, "mini-boss follows elite"):
		return
	if not _expect(combat.enemies[3].enemy_id == boss_id, "boss occupies final rank"):
		return

	# Enemy HP is clamped and death removes the enemy from the formation.
	if not _expect(combat.damage_enemy(normal_id, 500) == 80, "damage is capped at remaining HP"):
		return
	if not _expect(combat.get_leftmost_enemy_id() == elite_id, "formation closes after death"):
		return
	if not _expect(combat.get_enemy(normal_id) == null, "defeated enemy is removed"):
		return

	# Independent counters: Normal 5, Elite 4, Mini-boss 4, Boss 3.
	combat = CombatScript.new(100)
	boss_id = combat.add_enemy("Boss", "boss", 300, 20)
	elite_id = combat.add_enemy("Elite", "elite", 120, 12)
	normal_id = combat.add_enemy("Normal", "normal", 80, 8)
	mini_id = combat.add_enemy("Mini", "mini_boss", 180, 15)
	for settlement in range(2):
		var early_events: Array[Dictionary] = combat.on_piece_settled()
		if not _expect(early_events.is_empty(), "no enemy attacks before the shortest interval"):
			return
	var boss_events: Array[Dictionary] = combat.on_piece_settled()
	if not _expect(boss_events.size() == 1 and boss_events[0]["enemy_id"] == boss_id, "boss attacks on third settlement"):
		return
	if not _expect(combat.get_enemy(boss_id).attack_counter == 3, "boss counter resets independently"):
		return
	var fourth_events: Array[Dictionary] = combat.on_piece_settled()
	if not _expect(fourth_events.size() == 2, "elite and mini-boss attack on fourth settlement"):
		return
	if not _expect(fourth_events[0]["enemy_id"] == elite_id and fourth_events[1]["enemy_id"] == mini_id, "same-interval attacks resolve left to right"):
		return
	var fifth_events: Array[Dictionary] = combat.on_piece_settled()
	if not _expect(fifth_events.size() == 1 and fifth_events[0]["enemy_id"] == normal_id, "normal enemy attacks on fifth settlement"):
		return

	# Slow and Skip share one suppression token; a Boss is immune.
	combat = CombatScript.new(100)
	normal_id = combat.add_enemy("Normal", "normal", 80, 8)
	boss_id = combat.add_enemy("Boss", "boss", 300, 20)
	if not _expect(combat.apply_counter_suppression(normal_id), "normal accepts suppression"):
		return
	if not _expect(combat.apply_counter_suppression(normal_id), "reapplication refreshes shared token"):
		return
	if not _expect(not combat.apply_counter_suppression(boss_id), "boss is immune to suppression"):
		return
	var suppressed_events: Array[Dictionary] = combat.on_piece_settled()
	if not _expect(suppressed_events.is_empty(), "suppression skips one settlement decrement"):
		return
	if not _expect(combat.get_enemy(normal_id).attack_counter == 5, "suppressed counter remains unchanged"):
		return

	# Disabling pauses the counter; a zero counter attacks immediately on expiry.
	combat = CombatScript.new(100)
	normal_id = combat.add_enemy("Normal", "normal", 80, 8)
	for _i in range(4):
		combat.on_piece_settled()
	if not _expect(combat.get_enemy(normal_id).attack_counter == 1, "normal counter reaches one before disable"):
		return
	if not _expect(combat.apply_disabling_effect(normal_id, 2), "normal accepts disabling effect"):
		return
	combat.on_piece_settled()
	if not _expect(combat.get_enemy(normal_id).attack_counter == 1, "disabled counter pauses"):
		return
	combat.on_piece_settled()
	if not _expect(combat.get_enemy(normal_id).disabled_remaining_settlements == 0, "disable duration expires by settlements"):
		return
	combat.on_piece_settled()
	if not _expect(combat.get_enemy(normal_id).attack_counter == 5, "counter resumes after disable"):
		return
	if not _expect(not combat.apply_disabling_effect(normal_id, 1) or combat.get_enemy(normal_id).disabled_remaining_settlements == 1, "disable application remains valid"):
		return

	# A counter at zero while disabled attacks immediately when disable expires.
	combat = CombatScript.new(100)
	normal_id = combat.add_enemy("Normal", "normal", 80, 8)
	for _i in range(5):
		combat.on_piece_settled()
	if not _expect(combat.get_enemy(normal_id).attack_counter == 5, "first normal attack resets counter"):
		return
	combat.get_enemy(normal_id).attack_counter = 0
	if not _expect(combat.apply_disabling_effect(normal_id, 1), "second disable is accepted"):
		return
	combat.on_piece_settled()
	if not _expect(combat.get_enemy(normal_id).attack_counter == 5, "zero counter attacks immediately after disable ends"):
		return

	# Main bosses are immune to disabling effects.
	combat = CombatScript.new(100)
	boss_id = combat.add_enemy("Boss", "boss", 300, 20)
	if not _expect(not combat.apply_disabling_effect(boss_id, 3), "boss rejects disabling effect"):
		return

	# Shield refreshes to 20% max HP and is consumed once per attack action.
	combat = CombatScript.new(100)
	if not _expect(combat.apply_shield(20.0) == 20, "shield capacity is 20% maximum HP"):
		return
	combat.apply_shield(20.0)
	var shield_event: Dictionary = combat.apply_enemy_attack_action(1, [8, 7, 10])
	if not _expect(shield_event["shield_absorbed"] == 20, "one shield absorbs up to its capacity across combined hits"):
		return
	if not _expect(shield_event["player_damage"] == 5 and combat.player_hp == 95, "excess compound damage reaches player HP"):
		return
	if not _expect(combat.player_shield == 0, "shield expires after one attack action"):
		return
	combat.apply_shield(20.0)
	var small_hit: Dictionary = combat.apply_enemy_attack_action(1, [5])
	if not _expect(small_hit["shield_absorbed"] == 5 and combat.player_shield == 0, "unused shield capacity also expires after the attack"):
		return

	# Attack Weaken affects only the next attack, not its counter.
	combat = CombatScript.new(100)
	normal_id = combat.add_enemy("Normal", "normal", 80, 20)
	if not _expect(combat.apply_attack_weaken(normal_id), "normal accepts attack weaken"):
		return
	for _i in range(5):
		combat.on_piece_settled()
	if not _expect(combat.player_hp == 85, "weakened attack deals 75% damage, rounded down"):
		return
	if not _expect(not combat.get_enemy(normal_id).attack_weakened, "attack weaken expires after one attack"):
		return

	# Healing is capped and run death/victory are terminal.
	combat = CombatScript.new(100)
	combat.player_hp = 50
	if not _expect(combat.heal_player(25.0) == 25 and combat.player_hp == 75, "healing restores a max-HP percentage"):
		return
	if not _expect(combat.heal_player(100.0) == 25 and combat.player_hp == 100, "healing cannot exceed maximum HP"):
		return
	combat = CombatScript.new(10)
	combat.apply_enemy_attack_action(1, [12])
	if not _expect(combat.player_hp == 0 and combat.run_over and not combat.victory, "player death ends the run"):
		return

	print("Tertistopia combat foundation checks passed.")
	quit(0)
