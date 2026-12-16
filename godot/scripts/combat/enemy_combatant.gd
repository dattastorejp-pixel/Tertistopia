extends RefCounted
class_name EnemyCombatant

const ATTACK_INTERVALS := {
	"normal": 5,
	"elite": 4,
	"mini_boss": 4,
	"boss": 3,
}

var enemy_id: int
var spawn_order: int
var display_name: String
var enemy_type: String
var max_hp: int
var hp: int
var attack_damage: int
var attack_interval: int
var attack_counter: int
var disabled_remaining_settlements := 0
var counter_suppression_tokens := 0
var attack_weakened := false
var burn_damage := 0
var burn_remaining_settlements := 0
var burn_fresh := false


func _init(
	p_enemy_id: int,
	p_spawn_order: int,
	p_display_name: String,
	p_enemy_type: String,
	p_max_hp: int,
	p_attack_damage: int
) -> void:
	enemy_id = p_enemy_id
	spawn_order = p_spawn_order
	display_name = p_display_name
	enemy_type = p_enemy_type
	max_hp = maxi(1, p_max_hp)
	hp = max_hp
	attack_damage = maxi(0, p_attack_damage)
	attack_interval = int(ATTACK_INTERVALS.get(enemy_type, 5))
	attack_counter = attack_interval


func is_alive() -> bool:
	return hp > 0


func take_damage(amount: int) -> int:
	if not is_alive():
		return 0
	var applied := mini(maxi(0, amount), hp)
	hp -= applied
	return applied


func apply_disabling_effect(duration_settlements: int) -> bool:
	if enemy_type == "boss" or duration_settlements <= 0 or not is_alive():
		return false
	disabled_remaining_settlements = maxi(disabled_remaining_settlements, duration_settlements)
	return true


func apply_counter_suppression() -> bool:
	if enemy_type == "boss" or not is_alive():
		return false
	counter_suppression_tokens = 1
	return true


func advance_disable_for_settlement() -> bool:
	if disabled_remaining_settlements <= 0:
		return false
	disabled_remaining_settlements -= 1
	return true


func consume_counter_suppression() -> bool:
	if counter_suppression_tokens <= 0:
		return false
	counter_suppression_tokens = 0
	return true
