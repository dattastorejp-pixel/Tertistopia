extends SceneTree

const PieceData = preload("res://scripts/tetris/tetris_piece_data.gd")
const BoardScript = preload("res://scripts/tetris/tetris_board.gd")
const SessionScript = preload("res://scripts/tetris/tetris_session.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for piece_type: String in PieceData.PIECE_TYPES:
		assert(PieceData.cells_for(piece_type).size() == 4)
		for rotation in range(4):
			var rotated_cells := PieceData.cells_for(piece_type, rotation)
			assert(rotated_cells.size() == 4)
			assert(rotated_cells[0] != rotated_cells[1])

	var board = BoardScript.new()
	assert(board.cells.size() == 24)
	assert(board.cells[0].size() == 10)
	assert(board.can_place("T", Vector2i(3, 0), 0))
	assert(not board.can_place("I", Vector2i(-1, 0), 0))
	assert(not board.can_place("I", Vector2i(3, 22), 1))

	# Complete the bottom row except for the vertical I-piece's final cell.
	for x in range(BoardScript.WIDTH):
		if x != 2:
			board.cells[23][x] = {"piece_type": "O", "element": "Earth", "reacted": false}
	assert(board.lock_piece("I", Vector2i(0, 20), 1) == 1)
	assert(board.cells.size() == 24)
	assert(board.cells[0][0] == null)

	var session = SessionScript.new()
	assert(session.preview_types().size() == 3)
	assert(not session.active_piece_type.is_empty())
	assert(PieceData.PIECE_TYPES.has(session.active_piece_type))

	print("Tertistopia Tetris core checks passed.")
	quit()
