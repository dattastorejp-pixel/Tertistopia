extends RefCounted

const PIECE_TYPES: Array[String] = ["I", "O", "T", "S", "Z", "J", "L"]

const ELEMENTS: Dictionary = {
	"I": "Water",
	"O": "Earth",
	"T": "Chaos",
	"S": "Wind",
	"Z": "Fire",
	"J": "Electric",
	"L": "Heal",
}

# Coordinates use a 4x4 local matrix. Rotation is clockwise around that matrix.
const SHAPES: Dictionary = {
	"I": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)],
	"O": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(2, 1)],
	"T": [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	"S": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
	"Z": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
	"J": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	"L": [Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
}

# Initial palette is placeholder artwork; the element identities are authoritative.
const COLORS: Dictionary = {
	"I": Color("#39B9E8"),
	"O": Color("#B58B52"),
	"T": Color("#A76BE8"),
	"S": Color("#6CCF91"),
	"Z": Color("#E75B4D"),
	"J": Color("#F4D44D"),
	"L": Color("#F1A8D8"),
}


static func cells_for(piece_type: String, rotation: int = 0) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not SHAPES.has(piece_type):
		return result

	for source_cell: Vector2i in SHAPES[piece_type]:
		var cell := source_cell
		if piece_type != "O":
			for _turn in range(posmod(rotation, 4)):
				cell = Vector2i(3 - cell.y, cell.x)
		result.append(cell)

	return result


static func color_for(piece_type: String) -> Color:
	return COLORS.get(piece_type, Color.WHITE)
