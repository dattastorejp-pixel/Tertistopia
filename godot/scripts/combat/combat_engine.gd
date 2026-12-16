extends RefCounted
class_name CombatEngine

const EnemyScript = preload("res://scripts/combat/enemy_combatant.gd")
const ReactionCatalogue = preload("res://scripts/tetris/elemental_reaction_catalogue.gd")

signal player_updated(current_hp: int, maximum_hp: int, shield: int)
signal enemy_updated(enemy_id: int)
signal enemy_defeated(enemy_id: int)
signal enemy_attack_resolved(event: Dictionary)
signal reaction_resolved(event: Dictionary)
signal run_ended(victory: bool)

var player_max_hp: int
var player_hp: int
var player_shield := 0
var enemies: Array = []
var next_enemy_id := 1
var next_spawn_order := 0
var run_over := false
var victory := false
var auto_finish_when_all_enemies_defeated := true


func _init(maximum_player_hp: int = 100) -> void:
	player_max_hp = maxi(1, maximum_player_hp)
	player_hp = player_max_hp


func add_enemy(
	display_name: String,
	enemy_type: String,
	maximum_hp: int,
	attack_damage: int
) -> int:
	if run_over or not EnemyScript.ATTACK_INTERVALS.has(enemy_type):
		return -1
	var enemy = EnemyScript.new(
		next_enemy_id,
		next_spawn_order,
		display_name,
		enemy_type,
		maximum_hp,
		attack_damage
	)
	next_enemy_id += 1
	next_spawn_order += 1
	var insert_at := enemies.size()
	for index in range(enemies.size()):
		if _formation_rank(enemy.enemy_type) < _formation_rank(enemies[index].enemy_type):
			insert_at = index
			break
	enemies.insert(insert_at, enemy)
	return enemy.enemy_id


func get_enemy(enemy_id: int):
	for enemy in enemies:
		if enemy.enemy_id == enemy_id:
			return enemy
	return null


func get_leftmost_enemy_id() -> int:
	if enemies.is_empty():
		return -1
	return enemies[0].enemy_id


func damage_enemy(enemy_id: int, amount: int) -> int:
	var enemy_index := _enemy_index(enemy_id)
	if enemy_index < 0:
		return 0
	var enemy = enemies[enemy_index]
	var applied: int = enemy.take_damage(amount)
	if applied <= 0:
		return 0
	enemy_updated.emit(enemy_id)
	if not enemy.is_alive():
		enemies.remove_at(enemy_index)
		enemy_defeated.emit(enemy_id)
		if enemies.is_empty() and auto_finish_when_all_enemies_defeated:
			_finish_run(true)
	return applied


func damage_leftmost_enemy(amount: int) -> int:
	var target_id := get_leftmost_enemy_id()
	if target_id < 0:
		return 0
	return damage_enemy(target_id, amount)


# Converts a board reaction event into combat effects. The event carries the
# catalogue definition attached by TetrisSession after board-side detection.
func resolve_reaction_events(
	reactions: Array,
	attack_bonus_percent: float = 0.0
) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for reaction: Dictionary in reactions:
		results.append(resolve_reaction_event(reaction, attack_bonus_percent))
	return results


func resolve_reaction_event(
	reaction: Dictionary,
	attack_bonus_percent: float = 0.0
) -> Dictionary:
	if run_over:
		return {"resolved": false, "reason": "run_over"}

	var reaction_key := str(reaction.get("reaction_key", ""))
	var definition: Dictionary = reaction.get("definition", {})
	if definition.is_empty():
		definition = ReactionCatalogue.get_definition(reaction_key)
	if definition.is_empty():
		return {"resolved": false, "reason": "unknown_reaction", "reaction_key": reaction_key}

	var piece_count := int(reaction.get("piece_count", 0))
	if piece_count != 2 and piece_count != 3:
		return {"resolved": false, "reason": "invalid_piece_count", "reaction_key": reaction_key}

	var base_damage := 10.0 if piece_count == 2 else 15.0
	var attack_multiplier := 1.0 + attack_bonus_percent / 100.0
	var piece_multiplier := 1.0 + 0.05 * float(piece_count)
	var reaction_multiplier := float(definition.get("multiplier", 1.0))
	var final_damage := maxi(0, int(floor(base_damage * attack_multiplier * piece_multiplier * reaction_multiplier)))

	var target_ids: Array[int] = []
	if str(definition.get("target", "single")) == "all":
		for enemy in enemies:
			target_ids.append(enemy.enemy_id)
	else:
		var leftmost_id := get_leftmost_enemy_id()
		if leftmost_id >= 0:
			target_ids.append(leftmost_id)

	for target_id in target_ids:
		damage_enemy(target_id, final_damage)

	var surviving_targets: Array[int] = []
	for target_id in target_ids:
		if get_enemy(target_id) != null:
			surviving_targets.append(target_id)

	var effect_targets := _reaction_effect_targets(reaction_key, str(definition.get("target", "single")), surviving_targets)
	var effects: Array = definition.get("effects", [])
	for effect_value in effects:
		var effect := str(effect_value)
		for target_id in effect_targets:
			match effect:
				"slow", "skip":
					apply_counter_suppression(target_id)
				"burn":
					apply_burn(target_id, int(floor(float(final_damage) * 0.20)))
				"attack_weaken":
					apply_attack_weaken(target_id)

	var healing_percent := float(definition.get("healing_percent", 0.0))
	var shield_percent := float(definition.get("shield_percent", 0.0))
	if healing_percent > 0.0:
		heal_player(healing_percent)
	if shield_percent > 0.0:
		apply_shield(shield_percent)

	var result := {
		"resolved": true,
		"reaction_key": reaction_key,
		"reaction_name": str(definition.get("name", reaction_key)),
		"piece_count": piece_count,
		"damage": final_damage,
		"target_ids": target_ids,
		"surviving_target_ids": surviving_targets,
		"effect_target_ids": effect_targets,
		"effects": effects.duplicate(),
		"healing_percent": healing_percent,
		"shield_percent": shield_percent,
	}
	reaction_resolved.emit(result)
	return result


func _reaction_effect_targets(
	reaction_key: String,
	target_type: String,
	survivors: Array[int]
) -> Array[int]:
	if target_type != "all":
		return survivors.duplicate()
	# These catalogue entries explicitly restrict their secondary status to
	# the leftmost survivor even though their damage is area-of-effect.
	if reaction_key in ["Electric+Heal", "Chaos+Electric+Heal"]:
		return survivors.slice(0, mini(1, survivors.size()))
	if reaction_key in ["Fire+Heal+Wind", "Electric+Fire+Heal"]:
		return survivors.slice(0, mini(1, survivors.size()))
	return survivors.duplicate()


func apply_burn(enemy_id: int, tick_damage: int) -> bool:
	var enemy = get_enemy(enemy_id)
	if enemy == null or tick_damage <= 0:
		return false
	enemy.burn_damage = maxi(enemy.burn_damage, tick_damage)
	enemy.burn_remaining_settlements = 2
	enemy.burn_fresh = true
	enemy_updated.emit(enemy_id)
	return true


func apply_counter_suppression(enemy_id: int) -> bool:
	var enemy = get_enemy(enemy_id)
	if enemy == null:
		return false
	var applied: bool = enemy.apply_counter_suppression()
	if applied:
		enemy_updated.emit(enemy_id)
	return applied


func apply_disabling_effect(enemy_id: int, duration_settlements: int) -> bool:
	var enemy = get_enemy(enemy_id)
	if enemy == null:
		return false
	var applied: bool = enemy.apply_disabling_effect(duration_settlements)
	if applied:
		enemy_updated.emit(enemy_id)
	return applied


func apply_attack_weaken(enemy_id: int) -> bool:
	var enemy = get_enemy(enemy_id)
	if enemy == null:
		return false
	enemy.attack_weakened = true
	enemy_updated.emit(enemy_id)
	return true


func heal_player(percent_of_maximum: float) -> int:
	if run_over or percent_of_maximum <= 0.0:
		return 0
	var requested := int(floor(float(player_max_hp) * percent_of_maximum / 100.0))
	var restored := mini(requested, player_max_hp - player_hp)
	player_hp += restored
	if restored > 0:
		player_updated.emit(player_hp, player_max_hp, player_shield)
	return restored


func apply_shield(percent_of_maximum: float) -> int:
	if run_over or percent_of_maximum <= 0.0:
		return 0
	player_shield = int(floor(float(player_max_hp) * percent_of_maximum / 100.0))
	player_updated.emit(player_hp, player_max_hp, player_shield)
	return player_shield


# Call exactly once after each tetromino has settled and its reaction events
# have been resolved. Burn ticks occur at the end of subsequent settlements.
func on_piece_settled() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if run_over:
		return events

	for enemy in enemies.duplicate():
		if not enemy.is_alive():
			continue

		var was_disabled: bool = enemy.advance_disable_for_settlement()
		if was_disabled:
			enemy_updated.emit(enemy.enemy_id)
			if enemy.disabled_remaining_settlements > 0 or enemy.attack_counter > 0:
				continue
			events.append(_perform_enemy_attack(enemy))
		elif enemy.consume_counter_suppression():
			enemy_updated.emit(enemy.enemy_id)
			continue
		else:
			enemy.attack_counter -= 1
			enemy_updated.emit(enemy.enemy_id)
			if enemy.attack_counter > 0:
				continue
			events.append(_perform_enemy_attack(enemy))

		if run_over:
			break

	if not run_over:
		_tick_burns()
	return events


func _tick_burns() -> void:
	var enemy_ids: Array[int] = []
	for enemy in enemies:
		if enemy.burn_remaining_settlements > 0:
			enemy_ids.append(enemy.enemy_id)
	for enemy_id in enemy_ids:
		var enemy = get_enemy(enemy_id)
		if enemy == null:
			continue
		if enemy.burn_fresh:
			enemy.burn_fresh = false
			continue
		var tick_damage: int = enemy.burn_damage
		enemy.burn_remaining_settlements -= 1
		if enemy.burn_remaining_settlements <= 0:
			enemy.burn_damage = 0
		damage_enemy(enemy_id, tick_damage)


# One enemy attack action may contain several hits. Shield is consumed once
# against the combined action, never once per hit.
func apply_enemy_attack_action(enemy_id: int, damage_parts: Array) -> Dictionary:
	var total_damage := 0
	for part in damage_parts:
		total_damage += maxi(0, part)
	var absorbed := mini(player_shield, total_damage)
	player_shield = 0
	var hp_damage := mini(player_hp, total_damage - absorbed)
	player_hp -= hp_damage
	var event := {
		"enemy_id": enemy_id,
		"total_damage": total_damage,
		"shield_absorbed": absorbed,
		"player_damage": hp_damage,
		"player_hp": player_hp,
		"shield_remaining": player_shield,
	}
	player_updated.emit(player_hp, player_max_hp, player_shield)
	if player_hp <= 0:
		_finish_run(false)
		event["shield_remaining"] = player_shield
	return event


func _perform_enemy_attack(enemy) -> Dictionary:
	var raw_damage: int = enemy.attack_damage
	var final_damage := raw_damage
	if enemy.attack_weakened:
		final_damage = int(floor(float(raw_damage) * 0.75))
		enemy.attack_weakened = false
	enemy.attack_counter = enemy.attack_interval
	var event := apply_enemy_attack_action(enemy.enemy_id, [final_damage])
	event["attack_counter"] = enemy.attack_counter
	enemy_updated.emit(enemy.enemy_id)
	enemy_attack_resolved.emit(event)
	return event


func _enemy_index(enemy_id: int) -> int:
	for index in range(enemies.size()):
		if enemies[index].enemy_id == enemy_id:
			return index
	return -1


func _formation_rank(enemy_type: String) -> int:
	match enemy_type:
		"normal":
			return 0
		"elite":
			return 1
		"mini_boss":
			return 2
		"boss":
			return 3
	return 4


func _finish_run(won: bool) -> void:
	if run_over:
		return
	run_over = true
	victory = won
	player_shield = 0
	player_updated.emit(player_hp, player_max_hp, player_shield)
	run_ended.emit(won)
