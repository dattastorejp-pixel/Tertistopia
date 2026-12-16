extends SceneTree

const BoardScript = preload("res://scripts/tetris/tetris_board.gd")
const ReactionEngine = preload("res://scripts/tetris/elemental_reaction_engine.gd")
const ReactionCatalogue = preload("res://scripts/tetris/elemental_reaction_catalogue.gd")


func _initialize() -> void:
	call_deferred("_run")


func _put(board: Object, x: int, y: int, piece_id: int, element: String, reacted: bool = false) -> void:
	board.cells[y][x] = {
		"piece_type": "I",
		"element": element,
		"piece_id": piece_id,
		"reacted": reacted,
	}


func _run() -> void:
	var engine = ReactionEngine.new()
	assert(ReactionCatalogue.all_definitions().size() == 70)
	for reaction_key: String in ReactionCatalogue.all_definitions().keys():
		assert(ReactionCatalogue.has_definition(reaction_key))
		assert(not ReactionCatalogue.get_definition(reaction_key).is_empty())

	# Pair detection: below has priority over left and right.
	var board = BoardScript.new()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 20, "Fire")
	var events: Array[Dictionary] = engine.resolve(board, 100)
	assert(events.size() == 1)
	assert(events[0]["piece_count"] == 2)
	assert(events[0]["reaction_key"] == "Fire+Water")
	assert(board.cells[10][5]["reacted"])
	assert(board.cells[11][5]["reacted"])

	# Three-piece groups take priority over an available pair.
	board.reset()
	_put(board, 4, 5, 100, "Water")
	_put(board, 4, 6, 20, "Earth")
	_put(board, 3, 6, 30, "Fire")
	_put(board, 8, 12, 40, "Chaos")
	_put(board, 8, 11, 100, "Water")
	events = engine.resolve(board, 100)
	assert(events.size() >= 1)
	assert(events[0]["piece_count"] == 3)
	assert(events[0]["reaction_key"] == "Earth+Fire+Water")

	# Diagonal contact is not adjacency.
	board.reset()
	_put(board, 2, 2, 100, "Water")
	_put(board, 3, 3, 20, "Fire")
	events = engine.resolve(board, 100)
	assert(events.is_empty())
	assert(not board.cells[2][2]["reacted"])
	assert(not board.cells[3][3]["reacted"])

	# A reacted tile cannot participate again.
	board.reset()
	_put(board, 5, 10, 100, "Water", true)
	_put(board, 5, 11, 20, "Fire")
	events = engine.resolve(board, 100)
	assert(events.is_empty())

	# Cells from the same tetromino are not separate participants.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 100, "Water")
	events = engine.resolve(board, 100)
	assert(events.is_empty())

	# Shape-aware scan: a lower occupied cell is considered before a higher one.
	board.reset()
	_put(board, 1, 5, 100, "Water")
	_put(board, 1, 6, 100, "Water")
	_put(board, 1, 7, 20, "Earth")
	_put(board, 2, 5, 30, "Fire")
	events = engine.resolve(board, 100)
	assert(events.size() == 1)
	assert(events[0]["cells"][0] == Vector2i(1, 6))
	assert(events[0]["reaction_key"] == "Earth+Water")


	# Repeated-element triple normalizes to its mixed pair reaction.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 20, "Fire")
	_put(board, 4, 11, 30, "Water")
	events = engine.resolve(board, 100)
	assert(events.size() == 1)
	assert(events[0]["piece_count"] == 3)
	assert(events[0]["reaction_key"] == "Fire+Water")
	assert(ReactionCatalogue.get_definition(events[0]["reaction_key"])["name"] == "Vapor")

	# Three same-element pieces retain a three-piece identity.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 5, 11, 20, "Water")
	_put(board, 4, 11, 30, "Water")
	events = engine.resolve(board, 100)
	assert(events.size() == 1)
	assert(events[0]["reaction_key"] == "Water+Water+Water")
	assert(ReactionCatalogue.get_definition(events[0]["reaction_key"])["name"] == "Tsunami")

	# Separate cells from the newly settled piece can trigger sequential reactions.
	board.reset()
	_put(board, 5, 10, 100, "Water")
	_put(board, 7, 10, 100, "Earth")
	_put(board, 5, 11, 20, "Fire")
	_put(board, 7, 11, 30, "Chaos")
	events = engine.resolve(board, 100)
	assert(events.size() == 2)
	assert(board.cells[10][5]["reacted"])
	assert(board.cells[10][7]["reacted"])
	assert(board.cells[10][6] == null)


	# Reaction resolution occurs before line clearing; reacted tiles in a
	# completed row are removed by that clear.
	board.reset()
	for x in range(4, BoardScript.WIDTH):
		_put(board, x, 23, 20, "Earth")
	assert(board.place_piece("I", Vector2i(0, 22), 0, 100) == 100)
	events = engine.resolve(board, 100)
	assert(events.size() == 1)
	assert(events[0]["reaction_key"] == "Earth+Water")
	assert(board.clear_full_lines() == 1)
	for x in range(BoardScript.WIDTH):
		assert(board.cells[23][x] == null)

	# Gray state persists when a surviving row falls during line compaction.
	board.reset()
	for x in range(BoardScript.WIDTH):
		_put(board, x, 23, 200 + x, "Earth")
	_put(board, 2, 22, 300, "Water", true)
	assert(board.clear_full_lines() == 1)
	assert(board.cells[23][2] != null)
	assert(board.cells[23][2]["reacted"])

	print("Tertistopia elemental reaction engine checks passed.")
	quit()
