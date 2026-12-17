extends RefCounted
class_name CombatEncounterSession

const TetrisSessionScript = preload("res://scripts/tetris/tetris_session.gd")
const CombatEngineScript = preload("res://scripts/combat/combat_engine.gd")
const EncounterCatalogue = preload("res://scripts/combat/encounter_catalogue.gd")

signal reactions_processed(results: Array)
signal enemy_settlement_processed(events: Array)
signal encounter_advanced(encounter_index: int, encounter_count: int, encounter_title: String)
signal campaign_loaded(encounter_count: int)
signal run_ended(victory: bool)

var tetris_session
var combat_engine
var attack_bonus_percent := 0.0
var campaign_id := ""
var campaign: Array[Dictionary] = []
var encounter_index := 0
var _settlement_in_progress := false
var _pending_encounter_advance := false


func _init(maximum_player_hp: int = 100, p_campaign_id: String = "") -> void:
	tetris_session = TetrisSessionScript.new()
	combat_engine = CombatEngineScript.new(maximum_player_hp)
	campaign_id = p_campaign_id
	if not campaign_id.is_empty():
		campaign = EncounterCatalogue.get_campaign(campaign_id)

	combat_engine.enemy_defeated.connect(_on_enemy_defeated)
	combat_engine.run_ended.connect(_on_run_ended)
	tetris_session.reactions_resolved.connect(_on_reactions_resolved)
	tetris_session.piece_locked.connect(_on_piece_locked)
	if not campaign_id.is_empty() and campaign.is_empty():
		push_error("Unknown or empty encounter campaign: %s" % campaign_id)
	elif not campaign.is_empty():
		_load_encounter(0)
		campaign_loaded.emit(campaign.size())


func get_current_encounter() -> Dictionary:
	if encounter_index < 0 or encounter_index >= campaign.size():
		return {}
	return campaign[encounter_index].duplicate(true)


func _load_encounter(index: int) -> void:
	if index < 0 or index >= campaign.size():
		return
	encounter_index = index
	var definition: Dictionary = campaign[encounter_index]
	combat_engine.auto_finish_when_all_enemies_defeated = encounter_index == campaign.size() - 1
	for enemy_data: Dictionary in definition.get("enemies", []):
		var enemy_id: int = combat_engine.add_enemy(
			str(enemy_data.get("name", "Unknown")),
			str(enemy_data.get("type", "normal")),
			int(enemy_data.get("hp", 1)),
			int(enemy_data.get("attack", 0))
		)
		if enemy_id < 0:
			push_error("Could not load enemy '%s' in encounter '%s'." % [
				str(enemy_data.get("name", "Unknown")),
				str(definition.get("id", "unknown"))
			])


func _on_enemy_defeated(_enemy_id: int) -> void:
	if not combat_engine.enemies.is_empty():
		return
	if encounter_index + 1 >= campaign.size():
		return

	# A tetromino may produce several reactions, and Burn can defeat an enemy
	# during settlement. Keep the old formation empty until the whole
	# settlement finishes so later reactions cannot spill into the next wave
	# and new enemies do not lose a counter step immediately on arrival.
	if _settlement_in_progress:
		_pending_encounter_advance = true
		return
	_advance_encounter()


func _advance_encounter() -> void:
	if combat_engine.run_over or not combat_engine.enemies.is_empty():
		return
	if encounter_index + 1 >= campaign.size():
		_pending_encounter_advance = false
		return

	_pending_encounter_advance = false
	_load_encounter(encounter_index + 1)
	var definition := get_current_encounter()
	encounter_advanced.emit(
		encounter_index,
		campaign.size(),
		str(definition.get("title", "Next encounter"))
	)


func _on_run_ended(victory: bool) -> void:
	run_ended.emit(victory)


func _on_reactions_resolved(reactions: Array) -> void:
	# TetrisSession emits this before piece_locked, once per locked piece.
	_settlement_in_progress = true
	var results: Array[Dictionary] = combat_engine.resolve_reaction_events(
		reactions,
		attack_bonus_percent
	)
	reactions_processed.emit(results)


func _on_piece_locked(_piece_type: String, _lines_cleared: int) -> void:
	# Reactions are applied before this signal. Advance counters and Burn
	# exactly once, then move to the next wave only after the full settlement.
	_settlement_in_progress = true
	var events: Array[Dictionary] = combat_engine.on_piece_settled()
	enemy_settlement_processed.emit(events)
	_settlement_in_progress = false
	if _pending_encounter_advance:
		_advance_encounter()
