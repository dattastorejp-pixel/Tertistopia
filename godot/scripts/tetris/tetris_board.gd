extends RefCounted

const WIDTH := 10
const HEIGHT := 24
const PieceData = preload("res://scripts/tetris/tetris_piece_data.gd")

var cells: Array = []


func _init() -> void:
	reset()


func reset() -> void:
	cells.clear()
	for _row_index in range(HEIGHT):
		cells.append(_empty_row())


func can_place(piece_type: String, origin: Vector2i, rotation: int) -> bool:
	for local_cell: Vector2i in PieceData.cells_for(piece_type, rotation):
		var board_cell := origin + local_cell
		if board_cell.x < 0 or board_cell.x >= WIDTH:
			return false
		if board_cell.y < 0 or board_cell.y >= HEIGHT:
			return false
		if cells[board_cell.y][board_cell.x] != null:
			return false
	return true


func lock_piece(piece_type: String, origin: Vector2i, rotation: int) -> int:
	if not can_place(piece_type, origin, rotation):
		return -1

	for local_cell: Vector2i in PieceData.cells_for(piece_type, rotation):
		var board_cell := origin + local_cell
		cells[board_cell.y][board_cell.x] = {
			"piece_type": piece_type,
			"element": PieceData.ELEMENTS[piece_type],
			"reacted": false,
		}

	return clear_full_lines()


func clear_full_lines() -> int:
	var compacted_rows: Array = []
	var cleared_count := 0

	for row: Array in cells:
		var is_full := true
		for cell in row:
			if cell == null:
				is_full = false
				break

		if is_full:
			cleared_count += 1
		else:
			compacted_rows.append(row.duplicate())

	while compacted_rows.size() < HEIGHT:
		compacted_rows.push_front(_empty_row())

	cells = compacted_rows
	return cleared_count


func _empty_row() -> Array:
	var row: Array = []
	row.resize(WIDTH)
	row.fill(null)
	return row
