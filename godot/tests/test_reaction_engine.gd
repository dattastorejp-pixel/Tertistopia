extends SceneTree

const BoardScript = preload("res://scripts/tetris/tetris_board.gd")
const ReactionEngine = preload("res://scripts/tetris/elemental_reaction_engine.gd")
const ReactionCatalogue = preload("res://scripts/tetris/elemental_reaction_catalogue.gd")


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, label: String) -> bool:
	if not condition:
		push_error("Elemental reaction test failed: " + label)
		quit(1)
		return false
	return true


func _put(board: Object, x: int, y: int, piece_id: int, element: String, reacted: bool = false) -> void:
	board.cells[y][x] = {
		"piece_type": "I",
		"element": element,
		"piece_id": piece_id,
		"reacted": reacted,
	}


func _run() -> void:
	var engine = ReactionEngine.new()
	var definitions: Dictionary = ReactionCatalogue.all_definitions()
	if not _expect(definitions.size() == 70, "catalogue contains exactly 70 definitions"):
		return
	for reaction_key: String in definitions.keys():
		if not _expect(ReactionCatalogue.has_definition(reaction_key), "catalogue lookup exists for " + reaction_key):
			return
		if not _expect(not ReactionCatalogue.get_definition(reaction_key).is_empty(), "catalogue entry is not empty for " + reaction_key):
			return

	# Pair detection and below-neighbor selection.
	var board = BoardScript.new()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 20, "Fire")
	var events: Array[Dictionary] = engine.resolve(board, 100)
	if not _expect(events.size() == 1, "pair resolves exactly once"):
		return
	if not _expect(events[0]["piece_count"] == 2, "pair event has two pieces"):
		return
	if not _expect(events[0]["reaction_key"] == "Fire+Water", "pair key is normalized"):
		return
	if not _expect(board.cells[10][5]["reacted"] and board.cells[11][5]["reacted"], "pair cells become gray"):
		return
	if not _expect(ReactionCatalogue.get_definition(events[0]["reaction_key"])["name"] == "Vapor", "Water+Fire resolves to Vapor"):
		return

	# A valid pair is present earlier in scan order, but a later triple wins.
	board.reset()
	_put(board, 4, 5, 100, "Water")
	_put(board, 4, 6, 20, "Earth")
	_put(board, 3, 6, 30, "Fire")
	_put(board, 8, 11, 100, "Water")
	_put(board, 8, 12, 40, "Chaos")
	events = engine.resolve(board, 100)
	if not _expect(not events.is_empty(), "triple-priority test produces a reaction"):
		return
	if not _expect(events[0]["piece_count"] == 3, "triple is selected before available pair"):
		return
	if not _expect(events[0]["reaction_key"] == "Earth+Fire+Water", "triple elements are sorted"):
		return

	# Diagonal contact is not adjacency.
	board.reset()
	_put(board, 2, 2, 100, "Water")
	_put(board, 3, 3, 20, "Fire")
	events = engine.resolve(board, 100)
	if not _expect(events.is_empty(), "diagonal-only contact does not react"):
		return

	# A gray tile cannot participate again.
	board.reset()
	_put(board, 5, 10, 100, "Water", true)
	_put(board, 5, 11, 20, "Fire")
	events = engine.resolve(board, 100)
	if not _expect(events.is_empty(), "reacted tile is excluded"):
		return

	# Two adjacent cells belonging to the same tetromino are not two pieces.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 100, "Water")
	events = engine.resolve(board, 100)
	if not _expect(events.is_empty(), "same piece ID cannot form a reaction"):
		return

	# Shape-aware scan: bottommost occupied cell is considered first.
	board.reset()
	_put(board, 1, 5, 100, "Water")
	_put(board, 1, 6, 100, "Water")
	_put(board, 1, 7, 20, "Earth")
	_put(board, 2, 5, 30, "Fire")
	events = engine.resolve(board, 100)
	if not _expect(events.size() == 2, "both independent shape-aware pairs resolve sequentially"):
		return
	if not _expect(events[0]["cells"][0] == Vector2i(1, 6), "bottommost anchor cell is selected first"):
		return

	# Repeated-element triple normalizes to its mixed pair reaction.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 20, "Fire")
	_put(board, 4, 11, 30, "Water")
	events = engine.resolve(board, 100)
	if not _expect(events.size() == 1 and events[0]["piece_count"] == 3, "mixed repeated triple resolves"):
		return
	if not _expect(events[0]["reaction_key"] == "Fire+Water", "mixed repeated triple uses pair key"):
		return

	# Three same-element pieces retain a three-piece identity.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 20, "Water")
	_put(board, 4, 11, 30, "Water")
	events = engine.resolve(board, 100)
	if not _expect(events.size() == 1 and events[0]["reaction_key"] == "Water+Water+Water", "same-element triple has distinct key"):
		return
	if not _expect(ReactionCatalogue.get_definition(events[0]["reaction_key"])["name"] == "Tsunami", "Water triple resolves to Tsunami"):
		return

	# Separate cells from the newly settled piece can trigger sequential reactions.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 7, 10, 100, "Earth")
	_put(board, 5, 11, 20, "Fire")
	_put(board, 7, 11, 30, "Chaos")
	events = engine.resolve(board, 100)
	if not _expect(events.size() == 2, "new piece triggers sequential reactions through different cells"):
		return
	if not _expect(board.cells[10][5]["reacted"] and board.cells[10][7]["reacted"], "both participating new-piece cells become gray"):
		return
	if not _expect(board.cells[10][6] == null, "unrelated board cell remains empty"):
		return

	# Reaction resolution occurs before line clearing; reacted cells in the
	# completed row are removed by that clear.
	board.reset()
	for x in range(4, BoardScript.WIDTH):
		_put(board, x, 23, 20, "Earth")
	if not _expect(board.place_piece("I", Vector2i(0, 22), 0, 100) == 100, "line-completing piece is placed"):
		return
	events = engine.resolve(board, 100)
	if not _expect(events.size() == 1 and events[0]["reaction_key"] == "Earth+Water", "reaction resolves before line clear"):
		return
	if not _expect(board.clear_full_lines() == 1, "completed row clears"):
		return
	for x in range(BoardScript.WIDTH):
		if not _expect(board.cells[23][x] == null, "cleared row cell is empty"):
			return

	# Gray state persists when a surviving row falls during line compaction.
	board.reset()
	for x in range(BoardScript.WIDTH):
		_put(board, x, 23, 200 + x, "Earth")
	_put(board, 2, 22, 300, "Water", true)
	if not _expect(board.clear_full_lines() == 1, "full row clears during compaction"):
		return
	if not _expect(board.cells[23][2] != null and board.cells[23][2]["reacted"], "gray flag survives row movement"):
		return

	print("Tertistopia elemental reaction engine checks passed.")
	quit(0)
