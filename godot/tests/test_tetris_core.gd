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
			var unique_cells: Dictionary = {}
			assert(rotated_cells.size() == 4)
			for cell: Vector2i in rotated_cells:
				assert(cell.x >= 0 and cell.x < 4)
				assert(cell.y >= 0 and cell.y < 4)
				unique_cells[cell] = true
			assert(unique_cells.size() == 4)

	var board = BoardScript.new()
	assert(board.cells.size() == 24)
	assert(board.cells[0].size() == 10)
	assert(board.can_place("T", Vector2i(3, 0), 0))
	assert(not board.can_place("I", Vector2i(-1, 0), 0))
	assert(not board.can_place("I", Vector2i(3, 22), 1))

	board.cells[0][4] = {"piece_type": "O", "element": "Earth", "reacted": false}
	assert(not board.can_place("O", Vector2i(3, 0), 0))
	board.reset()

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
	var landing_origin: Vector2i = session.ghost_origin()
	assert(session.board.can_place(session.active_piece_type, landing_origin, session.active_rotation))
	assert(not session.board.can_place(session.active_piece_type, landing_origin + Vector2i.DOWN, session.active_rotation))
	session.try_move(Vector2i.LEFT)
	landing_origin = session.ghost_origin()
	assert(session.board.can_place(session.active_piece_type, landing_origin, session.active_rotation))
	assert(not session.board.can_place(session.active_piece_type, landing_origin + Vector2i.DOWN, session.active_rotation))
	session.hard_drop()
	assert(session.preview_types().size() == 3)

	print("Tertistopia Tetris core checks passed.")
	quit()
