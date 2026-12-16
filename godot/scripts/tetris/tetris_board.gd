extends RefCounted

const WIDTH := 10
const HEIGHT := 24
const PieceData = preload("res://scripts/tetris/tetris_piece_data.gd")

var cells: Array = []
var next_piece_id := 1


func _init() -> void:
	reset()


func reset() -> void:
	cells.clear()
	next_piece_id = 1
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


# Places all four cells but deliberately does not clear lines. The session runs
# reactions between placement and line clearing.
func place_piece(piece_type: String, origin: Vector2i, rotation: int, piece_id: int = -1) -> int:
	if not can_place(piece_type, origin, rotation):
		return -1

	var assigned_piece_id := piece_id
	if assigned_piece_id < 0:
		assigned_piece_id = next_piece_id
		next_piece_id += 1
	else:
		next_piece_id = maxi(next_piece_id, assigned_piece_id + 1)

	for local_cell: Vector2i in PieceData.cells_for(piece_type, rotation):
		var board_cell := origin + local_cell
		cells[board_cell.y][board_cell.x] = {
			"piece_type": piece_type,
			"element": PieceData.ELEMENTS[piece_type],
			"piece_id": assigned_piece_id,
			"reacted": false,
		}

	return assigned_piece_id


# Backward-compatible helper used by existing callers and core tests.
func lock_piece(piece_type: String, origin: Vector2i, rotation: int) -> int:
	if place_piece(piece_type, origin, rotation) < 0:
		return -1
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
