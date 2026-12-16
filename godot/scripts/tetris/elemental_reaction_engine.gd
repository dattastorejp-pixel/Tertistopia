extends RefCounted
class_name ElementalReactionEngine

const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i.DOWN,
	Vector2i.LEFT,
	Vector2i.RIGHT,
]


# Resolves every reaction involving cells of the newly settled piece.
# Each event contains the participating cells and piece IDs. Only those cells
# turn gray, allowing other cells from the same tetromino to trigger later
# reactions as the complete search restarts.
func resolve(board: Object, newly_locked_piece_id: int) -> Array[Dictionary]:
	var resolved: Array[Dictionary] = []

	# A tetromino has four cells and every reaction consumes at least one of
	# its unreacted cells, so four is a strict safety bound against bad state.
	while resolved.size() < 4:
		var candidate := _find_candidate(board, newly_locked_piece_id, 3)
		if candidate.is_empty():
			candidate = _find_candidate(board, newly_locked_piece_id, 2)
		if candidate.is_empty():
			break

		for cell_position: Vector2i in candidate["cells"]:
			var cell: Dictionary = board.cells[cell_position.y][cell_position.x]
			cell["reacted"] = true
			board.cells[cell_position.y][cell_position.x] = cell

		resolved.append(candidate)

	return resolved


func _find_candidate(board: Object, new_piece_id: int, required_size: int) -> Dictionary:
	var anchor_cells := _piece_cells(board, new_piece_id)
	for anchor_position: Vector2i in anchor_cells:
		for offset: Vector2i in NEIGHBOR_OFFSETS:
			var first_position: Vector2i = anchor_position + offset
			var first_cell := _cell_at(board, first_position)
			if first_cell.is_empty():
				continue
			var first_piece_id: int = int(first_cell.get("piece_id", -1))
			if first_piece_id < 0 or first_piece_id == new_piece_id:
				continue

			if required_size == 2:
				return _make_candidate(board, [anchor_position, first_position])

			# A three-piece group is a connected chain or triangle. Search from
			# the first neighboring piece, then from the anchor cell, preserving
			# bottommost/leftmost cell order and below/left/right neighbor order.
			var bridge_cells := _piece_cells(board, first_piece_id)
			for bridge_position: Vector2i in bridge_cells:
				for bridge_offset: Vector2i in NEIGHBOR_OFFSETS:
					var third_position: Vector2i = bridge_position + bridge_offset
					var third_cell := _cell_at(board, third_position)
					if _is_third_piece(third_cell, new_piece_id, first_piece_id):
						return _make_candidate(board, [anchor_position, first_position, third_position])

			for anchor_offset: Vector2i in NEIGHBOR_OFFSETS:
				var anchor_third_position: Vector2i = anchor_position + anchor_offset
				var anchor_third_cell := _cell_at(board, anchor_third_position)
				if _is_third_piece(anchor_third_cell, new_piece_id, first_piece_id):
					return _make_candidate(board, [anchor_position, first_position, anchor_third_position])

	return {}


func _is_third_piece(cell: Dictionary, new_piece_id: int, first_piece_id: int) -> bool:
	if cell.is_empty() or bool(cell.get("reacted", false)):
		return false
	var piece_id := int(cell.get("piece_id", -1))
	return piece_id >= 0 and piece_id != new_piece_id and piece_id != first_piece_id


func _make_candidate(board: Object, positions: Array[Vector2i]) -> Dictionary:
	var piece_ids: Array[int] = []
	var piece_elements: Array[String] = []
	var unique_elements: Array[String] = []
	for position: Vector2i in positions:
		var cell: Dictionary = board.cells[position.y][position.x]
		var piece_id := int(cell.get("piece_id", -1))
		var element := str(cell.get("element", ""))
		if not piece_ids.has(piece_id):
			piece_ids.append(piece_id)
		piece_elements.append(element)
		if not unique_elements.has(element):
			unique_elements.append(element)

	unique_elements.sort()
	var reaction_elements := unique_elements.duplicate()
	# Same-element groups retain their piece count. Mixed two-element triples
	# normalize to the corresponding two-element pair reaction.
	if unique_elements.size() == 1:
		reaction_elements.clear()
		for _index in range(piece_ids.size()):
			reaction_elements.append(unique_elements[0])

	return {
		"piece_count": piece_ids.size(),
		"piece_ids": piece_ids,
		"cells": positions,
		"piece_elements": piece_elements,
		"elements": unique_elements,
		"reaction_key": "+".join(reaction_elements),
	}


func _piece_cells(board: Object, piece_id: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if piece_id < 0:
		return result
	for y in range(board.HEIGHT - 1, -1, -1):
		for x in range(board.WIDTH):
			var cell = board.cells[y][x]
			if cell != null and int(cell.get("piece_id", -1)) == piece_id and not bool(cell.get("reacted", false)):
				result.append(Vector2i(x, y))
	return result


func _cell_at(board: Object, position: Vector2i) -> Dictionary:
	if position.x < 0 or position.x >= board.WIDTH:
		return {}
	if position.y < 0 or position.y >= board.HEIGHT:
		return {}
	var cell = board.cells[position.y][position.x]
	if cell == null or bool(cell.get("reacted", false)):
		return {}
	return cell
