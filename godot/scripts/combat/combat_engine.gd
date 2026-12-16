extends RefCounted
class_name CombatEngine

const EnemyScript = preload("res://scripts/combat/enemy_combatant.gd")

signal player_updated(current_hp: int, maximum_hp: int, shield: int)
signal enemy_updated(enemy_id: int)
signal enemy_defeated(enemy_id: int)
signal enemy_attack_resolved(event: Dictionary)
signal run_ended(victory: bool)

var player_max_hp: int
var player_hp: int
var player_shield := 0
var enemies: Array = []
var next_enemy_id := 1
var next_spawn_order := 0
var run_over := false
var victory := false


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
		if enemies.is_empty():
			_finish_run(true)
	return applied


func damage_leftmost_enemy(amount: int) -> int:
	var target_id := get_leftmost_enemy_id()
	if target_id < 0:
		return 0
	return damage_enemy(target_id, amount)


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


# Call exactly once after each tetromino has settled and reaction effects have
# been applied. Every enemy owns an independent settlement counter.
func on_piece_settled() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if run_over:
		return events

	for enemy in enemies:
		if not enemy.is_alive():
			continue

		var was_disabled: bool = enemy.advance_disable_for_settlement()
		if was_disabled:
			enemy_updated.emit(enemy.enemy_id)
			# A zero counter attacks as soon as the disabling effect expires.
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

	return events


# One enemy attack action may contain several hits. Shield is consumed once
# against the combined action, never once per hit.
func apply_enemy_attack_action(enemy_id: int, damage_parts: Array) -> Dictionary:
	var total_damage := 0
	for part in damage_parts:
		total_damage += maxi(0, part)
	var absorbed := mini(player_shield, total_damage)
	# Shield is a one-attack barrier: unused capacity expires after this action.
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
