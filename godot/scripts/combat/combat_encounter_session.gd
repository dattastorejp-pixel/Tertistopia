extends RefCounted
class_name CombatEncounterSession

const TetrisSessionScript = preload("res://scripts/tetris/tetris_session.gd")
const CombatEngineScript = preload("res://scripts/combat/combat_engine.gd")

signal reactions_processed(results: Array)
signal enemy_settlement_processed(events: Array)

var tetris_session
var combat_engine
var attack_bonus_percent := 0.0


func _init(maximum_player_hp: int = 100) -> void:
	tetris_session = TetrisSessionScript.new()
	combat_engine = CombatEngineScript.new(maximum_player_hp)
	tetris_session.reactions_resolved.connect(_on_reactions_resolved)
	tetris_session.piece_locked.connect(_on_piece_locked)


func _on_reactions_resolved(reactions: Array) -> void:
	var results: Array[Dictionary] = combat_engine.resolve_reaction_events(
		reactions,
		attack_bonus_percent
	)
	reactions_processed.emit(results)


func _on_piece_locked(_piece_type: String, _lines_cleared: int) -> void:
	# TetrisSession emits reactions_resolved before piece_locked, so statuses
	# are applied before this settlement advances enemy counters and Burn.
	var events: Array[Dictionary] = combat_engine.on_piece_settled()
	enemy_settlement_processed.emit(events)
