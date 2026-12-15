extends Control

const SessionScript = preload("res://scripts/tetris/tetris_session.gd")
const PieceData = preload("res://scripts/tetris/tetris_piece_data.gd")
const BoardScript = preload("res://scripts/tetris/tetris_board.gd")

# Prototype-only defaults. Difficulty-based values are not designed yet.
@export var gravity_interval_seconds := 1.0
@export var soft_drop_interval_seconds := 0.08

const BOARD_ORIGIN := Vector2(500, 32)
const CELL_SIZE := 24.0
const PREVIEW_ORIGIN := Vector2(810, 110)
const PREVIEW_CELL_SIZE := 17.0

var session
var last_clear_count := 0
var blocked_spawn := false

@onready var gravity_timer: Timer = $GravityTimer
@onready var left_button: Button = $LeftButton
@onready var right_button: Button = $RightButton
@onready var rotate_button: Button = $RotateButton
@onready var soft_drop_button: Button = $SoftDropButton
@onready var hard_drop_button: Button = $HardDropButton
@onready var back_button: Button = $BackButton


func _ready() -> void:
	session = SessionScript.new()
	session.updated.connect(queue_redraw)
	session.piece_locked.connect(_on_piece_locked)
	session.spawn_blocked.connect(_on_spawn_blocked)

	left_button.pressed.connect(_on_left_pressed)
	right_button.pressed.connect(_on_right_pressed)
	rotate_button.pressed.connect(_on_rotate_pressed)
	soft_drop_button.button_down.connect(_on_soft_drop_down)
	soft_drop_button.button_up.connect(_on_soft_drop_up)
	hard_drop_button.pressed.connect(_on_hard_drop_pressed)
	back_button.pressed.connect(_on_back_pressed)

	gravity_timer.wait_time = gravity_interval_seconds
	gravity_timer.timeout.connect(session.gravity_step)
	gravity_timer.start()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080B18"))

	if session == null:
		return

	var board_rect := Rect2(
		BOARD_ORIGIN,
		Vector2(BoardScript.WIDTH * CELL_SIZE, BoardScript.HEIGHT * CELL_SIZE)
	)
	draw_rect(board_rect, Color(0.04, 0.06, 0.13, 0.56))

	for y in range(BoardScript.HEIGHT):
		for x in range(BoardScript.WIDTH):
			var tile_rect := Rect2(
				BOARD_ORIGIN + Vector2(x * CELL_SIZE, y * CELL_SIZE),
				Vector2(CELL_SIZE, CELL_SIZE)
			)
			var tile = session.board.cells[y][x]
			if tile != null:
				var tile_color: Color
				if tile.get("reacted", false):
					tile_color = Color("#858A96")
				else:
					tile_color = PieceData.color_for(tile["piece_type"])
				_draw_tile(tile_rect, tile_color)
			draw_rect(tile_rect, Color(0.58, 0.64, 0.78, 0.28), false, 1.0)

	if not session.active_piece_type.is_empty():
		var landing_origin: Vector2i = session.ghost_origin()
		if landing_origin != session.active_origin:
			for local_cell: Vector2i in session.active_cells():
				var ghost_cell: Vector2i = landing_origin + local_cell
				var ghost_rect := Rect2(
					BOARD_ORIGIN + Vector2(ghost_cell.x * CELL_SIZE, ghost_cell.y * CELL_SIZE),
					Vector2(CELL_SIZE, CELL_SIZE)
				)
				_draw_ghost_tile(ghost_rect, PieceData.color_for(session.active_piece_type))

		for local_cell: Vector2i in session.active_cells():
			var board_cell: Vector2i = session.active_origin + local_cell
			if board_cell.y >= 0:
				var active_rect := Rect2(
					BOARD_ORIGIN + Vector2(board_cell.x * CELL_SIZE, board_cell.y * CELL_SIZE),
					Vector2(CELL_SIZE, CELL_SIZE)
				)
				_draw_tile(active_rect, PieceData.color_for(session.active_piece_type))

	var font: Font = get_theme_default_font()
	draw_string(font, Vector2(810, 76), "NEXT", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)

	var previews: Array = session.preview_types()
	for preview_index in range(previews.size()):
		var preview_type: String = previews[preview_index]
		var preview_top := PREVIEW_ORIGIN + Vector2(0, preview_index * 145)
		for local_cell: Vector2i in PieceData.cells_for(preview_type):
			var preview_rect := Rect2(
				preview_top + Vector2(local_cell.x * PREVIEW_CELL_SIZE, local_cell.y * PREVIEW_CELL_SIZE),
				Vector2(PREVIEW_CELL_SIZE, PREVIEW_CELL_SIZE)
			)
			_draw_tile(preview_rect, PieceData.color_for(preview_type))

	if last_clear_count > 0:
		draw_string(font, Vector2(810, 570), "Last clear: %d" % last_clear_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#A8F0C6"))

	if blocked_spawn:
		draw_string(font, Vector2(500, 625), "BOARD BLOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#FF8585"))
	else:
		draw_string(font, Vector2(500, 625), "10 × 24  |  Hold disabled  |  Touch controls", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#B7C2D8"))


func _draw_tile(rect: Rect2, color: Color) -> void:
	draw_rect(rect, color)
	draw_rect(rect, color.lightened(0.28), false, 1.5)


func _draw_ghost_tile(rect: Rect2, color: Color) -> void:
	var fill_color := color
	fill_color.a = 0.16
	var outline_color := color.lightened(0.45)
	outline_color.a = 0.9
	draw_rect(rect, fill_color)
	draw_rect(rect, outline_color, false, 2.0)


func _on_left_pressed() -> void:
	session.try_move(Vector2i.LEFT)


func _on_right_pressed() -> void:
	session.try_move(Vector2i.RIGHT)


func _on_rotate_pressed() -> void:
	session.try_rotate_clockwise()


func _on_soft_drop_down() -> void:
	gravity_timer.wait_time = soft_drop_interval_seconds
	gravity_timer.start()


func _on_soft_drop_up() -> void:
	gravity_timer.wait_time = gravity_interval_seconds
	gravity_timer.start()


func _on_hard_drop_pressed() -> void:
	session.hard_drop()


func _on_piece_locked(_piece_type: String, lines_cleared: int) -> void:
	last_clear_count = lines_cleared
	queue_redraw()


func _on_spawn_blocked() -> void:
	blocked_spawn = true
	gravity_timer.stop()
	queue_redraw()


func _on_back_pressed() -> void:
	gravity_timer.stop()
	var error := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Could not return to the main menu. Error: %s" % error)
