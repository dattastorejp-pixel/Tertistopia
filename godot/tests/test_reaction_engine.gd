extends SceneTree

const BoardScript = preload("res://scripts/tetris/tetris_board.gd")
const ReactionEngine = preload("res://scripts/tetris/elemental_reaction_engine.gd")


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
	_put(board, 8, 10, 40, "Chaos")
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

	print("Tertistopia elemental reaction engine checks passed.")
	quit()
