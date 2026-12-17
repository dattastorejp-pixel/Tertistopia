extends Control

const EncounterScript = preload("res://scripts/combat/combat_encounter_session.gd")
const PieceData = preload("res://scripts/tetris/tetris_piece_data.gd")
const BoardScript = preload("res://scripts/tetris/tetris_board.gd")
const SpriteLibrary = preload("res://scripts/visual/core_unit_sprite_library.gd")

const CAMPAIGN_ID := "prototype_gauntlet"

@export var gravity_interval_seconds := 1.0
@export var soft_drop_interval_seconds := 0.08

const BOARD_ORIGIN := Vector2(350, 74)
const CELL_SIZE := 21.0
const PREVIEW_CELL_SIZE := 15.0
const ENEMY_CARD_ORIGIN := Vector2(620, 190)
const ENEMY_CARD_SIZE := Vector2(145, 350)
const ENEMY_CARD_GAP := 10.0

var encounter
var session
var combat
var last_clear_count := 0
var battle_message := "Place pieces to trigger elemental reactions."
var battle_finished := false
var battle_result := ""
var core_sprite_frames: Dictionary = {}
var hero_sprite: AnimatedSprite2D
var enemy_sprites: Dictionary = {}

@onready var gravity_timer: Timer = $GravityTimer
@onready var left_button: Button = $LeftButton
@onready var right_button: Button = $RightButton
@onready var rotate_button: Button = $RotateButton
@onready var soft_drop_button: Button = $SoftDropButton
@onready var hard_drop_button: Button = $HardDropButton
@onready var back_button: Button = $BackButton


func _ready() -> void:
	encounter = EncounterScript.new(100, CAMPAIGN_ID)
	session = encounter.tetris_session
	combat = encounter.combat_engine

	core_sprite_frames = SpriteLibrary.load_core_frames()
	_setup_hero_sprite()
	_sync_enemy_sprites()

	session.updated.connect(queue_redraw)
	session.piece_locked.connect(_on_piece_locked)
	session.spawn_blocked.connect(_on_spawn_blocked)
	encounter.reactions_processed.connect(_on_reactions_processed)
	encounter.enemy_settlement_processed.connect(_on_enemy_settlement_processed)
	encounter.encounter_advanced.connect(_on_encounter_advanced)
	encounter.run_ended.connect(_on_run_ended)
	combat.player_updated.connect(_on_player_updated)
	combat.enemy_updated.connect(_on_enemy_updated)
	combat.enemy_defeated.connect(_on_enemy_defeated)
	combat.enemy_attack_resolved.connect(_on_enemy_attack_resolved)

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



func _setup_hero_sprite() -> void:
	if not core_sprite_frames.has("adventurer"):
		return
	hero_sprite = AnimatedSprite2D.new()
	hero_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero_sprite.sprite_frames = core_sprite_frames["adventurer"]
	hero_sprite.position = Vector2(158.0, 318.0)
	hero_sprite.scale = Vector2(2.0, 2.0)
	hero_sprite.z_index = 1
	hero_sprite.animation_finished.connect(_on_hero_animation_finished)
	add_child(hero_sprite)
	hero_sprite.play("idle")


func _on_hero_animation_finished() -> void:
	if is_instance_valid(hero_sprite) and hero_sprite.animation in ["attack", "hurt"]:
		hero_sprite.play("idle")


func _sync_enemy_sprites() -> void:
	var active_ids: Dictionary = {}
	for index in range(mini(combat.enemies.size(), 4)):
		var enemy = combat.enemies[index]
		var enemy_id: int = enemy.enemy_id
		active_ids[enemy_id] = true
		var card_position := ENEMY_CARD_ORIGIN + Vector2(index * (ENEMY_CARD_SIZE.x + ENEMY_CARD_GAP), 0.0)
		var sprite: AnimatedSprite2D
		if enemy_sprites.has(enemy_id):
			sprite = enemy_sprites[enemy_id]
		else:
			var sprite_key := _sprite_key_for_enemy(enemy.display_name, enemy.enemy_type)
			if not core_sprite_frames.has(sprite_key):
				continue
			sprite = AnimatedSprite2D.new()
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.sprite_frames = core_sprite_frames[sprite_key]
			sprite.scale = Vector2(1.3, 1.3)
			sprite.z_index = 1
			sprite.animation_finished.connect(_on_enemy_animation_finished.bind(enemy_id))
			add_child(sprite)
			enemy_sprites[enemy_id] = sprite
			sprite.play("idle")
		sprite.position = card_position + Vector2(72.0, 132.0)

	for existing_id in enemy_sprites.keys():
		if not active_ids.has(existing_id):
			var old_sprite: AnimatedSprite2D = enemy_sprites[existing_id]
			if old_sprite.animation != "die":
				old_sprite.queue_free()
				enemy_sprites.erase(existing_id)


func _on_enemy_animation_finished(enemy_id: int) -> void:
	if not enemy_sprites.has(enemy_id):
		return
	var sprite: AnimatedSprite2D = enemy_sprites[enemy_id]
	if sprite.animation == "die":
		sprite.queue_free()
		enemy_sprites.erase(enemy_id)
	elif sprite.animation in ["attack", "hurt"]:
		sprite.play("idle")


func _sprite_key_for_enemy(display_name: String, enemy_type: String) -> String:
	var normalized := display_name.to_lower().replace(" ", "_")
	if normalized == "outpost_guard":
		return "stone_trainee"
	if core_sprite_frames.has(normalized):
		return normalized
	match enemy_type:
		"elite":
			return "elite_warden"
		"mini_boss":
			return "gate_champion"
		"boss":
			return "gate_sovereign"
		_:
			return "stone_trainee"


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080B18"))
	_draw_battle_panels()
	_draw_player_panel()
	_draw_board()
	_draw_preview_row()
	_draw_enemy_formation()
	_draw_battle_footer()


func _draw_battle_panels() -> void:
	draw_rect(Rect2(18, 54, 282, 548), Color("#111A2D"))
	draw_rect(Rect2(330, 54, 250, 548), Color("#10182A"))
	draw_rect(Rect2(600, 54, 662, 548), Color("#111A2D"))
	var font := get_theme_default_font()
	draw_string(font, Vector2(38, 80), "PLAYER", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#75DCEB"))
	draw_string(font, Vector2(350, 80), "TETRIS BATTLE", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#75DCEB"))
	draw_string(font, Vector2(620, 80), "ENEMY FORMATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#75DCEB"))
	var current_encounter: Dictionary = encounter.get_current_encounter()
	draw_string(
		font,
		Vector2(620, 151),
		"WAVE %d / %d  •  %s" % [encounter.encounter_index + 1, encounter.campaign.size(), current_encounter.get("title", "")],
		HORIZONTAL_ALIGNMENT_LEFT,
		620,
		16,
		Color("#F5D58A")
	)


func _draw_player_panel() -> void:
	var font := get_theme_default_font()
	draw_string(font, Vector2(40, 112), "Adventurer", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	_draw_bar(Rect2(40, 128, 238, 16), combat.player_hp, combat.player_max_hp, Color("#E45D70"))
	draw_string(
		font,
		Vector2(40, 166),
		"HP  %d / %d" % [combat.player_hp, combat.player_max_hp],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		16,
		Color("#F3DDE2")
	)
	if combat.player_shield > 0:
		draw_string(font, Vector2(40, 190), "SHIELD  %d" % combat.player_shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#70C9FF"))

	draw_string(font, Vector2(40, 455), "ATTACK BONUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#AAB8D0"))
	draw_string(font, Vector2(40, 480), "%+d%%" % int(round(encounter.attack_bonus_percent)), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#F5D58A"))
	draw_string(font, Vector2(40, 548), "Tetris is your weapon.", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#B8C6DA"))


func _draw_board() -> void:
	var board_rect := Rect2(
		BOARD_ORIGIN,
		Vector2(BoardScript.WIDTH * CELL_SIZE, BoardScript.HEIGHT * CELL_SIZE)
	)
	draw_rect(board_rect, Color(0.035, 0.055, 0.10, 0.56))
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
				draw_rect(tile_rect, tile_color)
				draw_rect(tile_rect, tile_color.lightened(0.25), false, 1.0)
			draw_rect(tile_rect, Color(0.62, 0.72, 0.88, 0.28), false, 1.0)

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


func _draw_preview_row() -> void:
	var font := get_theme_default_font()
	draw_string(font, Vector2(620, 119), "NEXT", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#AAB8D0"))
	var previews: Array = session.preview_types()
	for preview_index in range(previews.size()):
		var preview_type: String = previews[preview_index]
		var preview_origin := Vector2(680 + preview_index * 170, 92)
		draw_string(font, Vector2(preview_origin.x, 119), str(preview_index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#71839E"))
		for local_cell: Vector2i in PieceData.cells_for(preview_type):
			var preview_rect := Rect2(
				preview_origin + Vector2(local_cell.x * PREVIEW_CELL_SIZE, local_cell.y * PREVIEW_CELL_SIZE),
				Vector2(PREVIEW_CELL_SIZE, PREVIEW_CELL_SIZE)
			)
			_draw_tile(preview_rect, PieceData.color_for(preview_type))


func _draw_enemy_formation() -> void:
	var font := get_theme_default_font()
	if combat.enemies.is_empty():
		draw_string(font, Vector2(650, 300), "All enemies defeated", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#9BE7B0"))
		return

	for index in range(combat.enemies.size()):
		if index >= 4:
			break
		var enemy = combat.enemies[index]
		var card_position := ENEMY_CARD_ORIGIN + Vector2(index * (ENEMY_CARD_SIZE.x + ENEMY_CARD_GAP), 0)
		var card_rect := Rect2(card_position, ENEMY_CARD_SIZE)
		draw_rect(card_rect, Color("#1B2940"))
		draw_rect(card_rect, Color("#425776"), false, 2.0)
		draw_string(font, card_position + Vector2(10, 27), enemy.display_name, HORIZONTAL_ALIGNMENT_LEFT, 124, 14, Color.WHITE)
		draw_string(font, card_position + Vector2(10, 49), enemy.enemy_type.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#9FB6D4"))
		_draw_bar(
			Rect2(card_position.x + 10, card_position.y + 190, 125, 13),
			enemy.hp,
			enemy.max_hp,
			Color("#D95E6D")
		)
		draw_string(
			font,
			card_position + Vector2(10, 225),
			"HP  %d / %d" % [enemy.hp, enemy.max_hp],
			HORIZONTAL_ALIGNMENT_LEFT,
			130,
			12,
			Color("#E4EAF4")
		)
		draw_string(
			font,
			card_position + Vector2(10, 262),
			"ATTACK IN",
			HORIZONTAL_ALIGNMENT_LEFT,
			130,
			11,
			Color("#AAB8D0")
		)
		draw_string(
			font,
			card_position + Vector2(10, 286),
			str(enemy.attack_counter),
			HORIZONTAL_ALIGNMENT_LEFT,
			130,
			22,
			Color("#F4D18A")
		)
		var statuses: Array[String] = []
		if enemy.burn_remaining_settlements > 0:
			statuses.append("BURN")
		if enemy.counter_suppression_tokens > 0:
			statuses.append("SLOW / SKIP")
		if enemy.disabled_remaining_settlements > 0:
			statuses.append("DISABLED")
		if enemy.attack_weakened:
			statuses.append("WEAKEN")
		if not statuses.is_empty():
			draw_string(font, card_position + Vector2(10, 324), ", ".join(PackedStringArray(statuses)), HORIZONTAL_ALIGNMENT_LEFT, 130, 10, Color("#F0B978"))


func _draw_battle_footer() -> void:
	var font := get_theme_default_font()
	if last_clear_count > 0:
		draw_string(font, Vector2(350, 610), "LAST LINE CLEAR: %d" % last_clear_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#9BE7B0"))
	draw_string(font, Vector2(620, 610), battle_message, HORIZONTAL_ALIGNMENT_LEFT, 630, 14, Color("#D5E0F0"))
	if battle_finished:
		var result_color := Color("#9BE7B0") if battle_result == "VICTORY" else Color("#FF8C98")
		draw_string(font, Vector2(760, 580), battle_result, HORIZONTAL_ALIGNMENT_CENTER, 300, 28, result_color)


func _draw_bar(rect: Rect2, current: int, maximum: int, fill_color: Color) -> void:
	draw_rect(rect, Color("#30394A"))
	var ratio := clampf(float(current) / float(maximum), 0.0, 1.0) if maximum > 0 else 0.0
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * ratio, rect.size.y)), fill_color)


func _draw_tile(rect: Rect2, color: Color) -> void:
	draw_rect(rect, color)
	draw_rect(rect, color.lightened(0.28), false, 1.0)


func _draw_ghost_tile(rect: Rect2, color: Color) -> void:
	var fill_color := color
	fill_color.a = 0.16
	var outline_color := color.lightened(0.45)
	outline_color.a = 0.9
	draw_rect(rect, fill_color)
	draw_rect(rect, outline_color, false, 2.0)


func _on_left_pressed() -> void:
	if _can_play():
		session.try_move(Vector2i.LEFT)


func _on_right_pressed() -> void:
	if _can_play():
		session.try_move(Vector2i.RIGHT)


func _on_rotate_pressed() -> void:
	if _can_play():
		session.try_rotate_clockwise()


func _on_soft_drop_down() -> void:
	if _can_play():
		gravity_timer.wait_time = soft_drop_interval_seconds
		gravity_timer.start()


func _on_soft_drop_up() -> void:
	if not battle_finished:
		gravity_timer.wait_time = gravity_interval_seconds
		gravity_timer.start()


func _on_hard_drop_pressed() -> void:
	if _can_play():
		session.hard_drop()


func _can_play() -> bool:
	return not battle_finished and not session.game_over and not combat.run_over


func _on_piece_locked(_piece_type: String, lines_cleared: int) -> void:
	last_clear_count = lines_cleared
	queue_redraw()


func _on_reactions_processed(results: Array) -> void:
	var any_resolved := false
	for result: Dictionary in results:
		if result.get("resolved", false):
			any_resolved = true
			battle_message = "%s  •  %d damage" % [result.get("reaction_name", "Reaction"), result.get("damage", 0)]
			for target_id_value in result.get("target_ids", []):
				var target_id := int(target_id_value)
				if combat.get_enemy(target_id) != null and enemy_sprites.has(target_id):
					enemy_sprites[target_id].play("hurt")
	if any_resolved and is_instance_valid(hero_sprite):
		hero_sprite.play("attack")
	queue_redraw()


func _on_enemy_settlement_processed(events: Array) -> void:
	if not events.is_empty():
		battle_message = "Enemy attack resolved."
	queue_redraw()


func _on_player_updated(_current_hp: int, _maximum_hp: int, _shield: int) -> void:
	queue_redraw()


func _on_enemy_updated(_enemy_id: int) -> void:
	queue_redraw()


func _on_enemy_defeated(enemy_id: int) -> void:
	battle_message = "Enemy %d defeated." % enemy_id
	if enemy_sprites.has(enemy_id):
		enemy_sprites[enemy_id].play("die")
	# Keep the defeated sprite in its death animation, but immediately pack
	# surviving enemies into the leftmost formation slots.
	_sync_enemy_sprites()
	queue_redraw()


func _on_enemy_attack_resolved(event: Dictionary) -> void:
	battle_message = "Enemy attack: %d damage  •  %d shield absorbed" % [
		event.get("player_damage", 0),
		event.get("shield_absorbed", 0)
	]
	var attacker_id := int(event.get("enemy_id", -1))
	if enemy_sprites.has(attacker_id):
		enemy_sprites[attacker_id].play("attack")
	if is_instance_valid(hero_sprite):
		hero_sprite.play("hurt")
	queue_redraw()


func _on_encounter_advanced(encounter_index: int, encounter_count: int, encounter_title: String) -> void:
	battle_message = "Wave %d / %d cleared. %s approaches." % [encounter_index, encounter_count, encounter_title]
	_sync_enemy_sprites()
	queue_redraw()


func _on_run_ended(victory: bool) -> void:
	battle_finished = true
	battle_result = "VICTORY" if victory else "DEFEAT"
	battle_message = "Encounter complete." if victory else "Your HP reached zero."
	if not victory and is_instance_valid(hero_sprite):
		hero_sprite.play("die")
	gravity_timer.stop()
	_set_combat_controls_enabled(false)
	queue_redraw()


func _on_spawn_blocked() -> void:
	battle_finished = true
	battle_result = "BOARD BLOCKED"
	battle_message = "The Tetris board is blocked."
	gravity_timer.stop()
	_set_combat_controls_enabled(false)
	queue_redraw()


func _set_combat_controls_enabled(enabled: bool) -> void:
	left_button.disabled = not enabled
	right_button.disabled = not enabled
	rotate_button.disabled = not enabled
	soft_drop_button.disabled = not enabled
	hard_drop_button.disabled = not enabled


func _on_back_pressed() -> void:
	gravity_timer.stop()
	var error := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Could not return to the main menu. Error: %s" % error)
