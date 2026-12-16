extends RefCounted

signal updated
signal piece_locked(piece_type: String, lines_cleared: int)
signal reactions_resolved(reactions: Array)
signal spawn_blocked

const PieceData = preload("res://scripts/tetris/tetris_piece_data.gd")
const BoardScript = preload("res://scripts/tetris/tetris_board.gd")
const ReactionEngine = preload("res://scripts/tetris/elemental_reaction_engine.gd")
const ReactionCatalogue = preload("res://scripts/tetris/elemental_reaction_catalogue.gd")

const SPAWN_ORIGIN := Vector2i(3, 0)

var board = BoardScript.new()
var reaction_engine = ReactionEngine.new()
var next_piece_id := 1
var last_reactions: Array[Dictionary] = []
var random := RandomNumberGenerator.new()
var next_queue: Array[String] = []
var active_piece_type := ""
var active_origin := SPAWN_ORIGIN
var active_rotation := 0
var game_over := false


func _init() -> void:
	random.randomize()
	board.reset()
	for _index in range(3):
		next_queue.append(_random_piece())
	spawn_next_piece()


func _random_piece() -> String:
	# Independent uniform draw: deliberately not a 7-bag randomizer.
	return PieceData.PIECE_TYPES[random.randi_range(0, PieceData.PIECE_TYPES.size() - 1)]


func preview_types() -> Array:
	return next_queue.duplicate()


func active_cells() -> Array[Vector2i]:
	if active_piece_type.is_empty():
		return []
	return PieceData.cells_for(active_piece_type, active_rotation)


func ghost_origin() -> Vector2i:
	if game_over or active_piece_type.is_empty():
		return Vector2i(-1, -1)

	var landing_origin := active_origin
	while board.can_place(active_piece_type, landing_origin + Vector2i.DOWN, active_rotation):
		landing_origin.y += 1
	return landing_origin


func spawn_next_piece() -> void:
	if game_over:
		return

	active_piece_type = next_queue.pop_front()
	next_queue.append(_random_piece())
	active_origin = SPAWN_ORIGIN
	active_rotation = 0

	if not board.can_place(active_piece_type, active_origin, active_rotation):
		active_piece_type = ""
		game_over = true
		spawn_blocked.emit()

	updated.emit()


func try_move(offset: Vector2i) -> bool:
	if game_over or active_piece_type.is_empty():
		return false

	var candidate := active_origin + offset
	if not board.can_place(active_piece_type, candidate, active_rotation):
		return false

	active_origin = candidate
	updated.emit()
	return true


func try_rotate_clockwise() -> bool:
	if game_over or active_piece_type.is_empty() or active_piece_type == "O":
		return false

	var candidate_rotation := (active_rotation + 1) % 4
	# Conservative classic-style rotation: rotate in place; no SRS wall kicks.
	if not board.can_place(active_piece_type, active_origin, candidate_rotation):
		return false

	active_rotation = candidate_rotation
	updated.emit()
	return true


func soft_drop() -> bool:
	if game_over or active_piece_type.is_empty():
		return false

	if board.can_place(active_piece_type, active_origin + Vector2i.DOWN, active_rotation):
		active_origin.y += 1
		updated.emit()
		return true

	lock_active_piece()
	return false


func hard_drop() -> void:
	if game_over or active_piece_type.is_empty():
		return

	while board.can_place(active_piece_type, active_origin + Vector2i.DOWN, active_rotation):
		active_origin.y += 1

	lock_active_piece()


func gravity_step() -> void:
	soft_drop()


func lock_active_piece() -> void:
	if game_over or active_piece_type.is_empty():
		return

	var locked_type := active_piece_type
	var locked_piece_id := next_piece_id
	next_piece_id += 1
	if board.place_piece(locked_type, active_origin, active_rotation, locked_piece_id) < 0:
		game_over = true
		active_piece_type = ""
		spawn_blocked.emit()
		updated.emit()
		return

	active_piece_type = ""
	last_reactions = reaction_engine.resolve(board, locked_piece_id)
	for reaction_index in range(last_reactions.size()):
		var reaction_event: Dictionary = last_reactions[reaction_index]
		reaction_event["definition"] = ReactionCatalogue.get_definition(str(reaction_event["reaction_key"]))
		last_reactions[reaction_index] = reaction_event
	if not last_reactions.is_empty():
		reactions_resolved.emit(last_reactions.duplicate(true))

	# Chosen processing order: settle -> resolve all reactions -> clear lines.
	var cleared_lines := board.clear_full_lines()
	piece_locked.emit(locked_type, cleared_lines)
	spawn_next_piece()
