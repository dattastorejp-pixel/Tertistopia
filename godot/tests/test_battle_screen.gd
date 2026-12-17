extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, label: String) -> bool:
	if not condition:
		push_error("Battle screen test failed: " + label)
		quit(1)
		return false
	return true


func _run() -> void:
	var packed: PackedScene = load("res://scenes/tetris_game.tscn")
	if not _expect(packed != null, "battle scene resource loads"):
		return
	var screen = packed.instantiate()
	root.add_child(screen)
	await process_frame

	if not _expect(screen.encounter != null and screen.combat != null, "battle screen creates encounter and combat engine"):
		return
	if not _expect(screen.session == screen.encounter.tetris_session, "battle screen uses the encounter-owned Tetris session"):
		return
	if not _expect(screen.combat.enemies.size() == 2, "prototype campaign loads the first two-enemy formation"):
		return
	if not _expect(screen.hero_sprite != null, "approved adventurer sprite loads"):
		return
	if not _expect(screen.hero_sprite.sprite_frames.has_animation("idle") and screen.hero_sprite.sprite_frames.has_animation("attack") and screen.hero_sprite.sprite_frames.has_animation("hurt") and screen.hero_sprite.sprite_frames.has_animation("die"), "hero has all four core animations"):
		return
	if not _expect(screen.enemy_sprites.size() == 2, "initial enemy formation receives core sprites"):
		return
	var enemy_id: int = screen.combat.get_leftmost_enemy_id()
	if not _expect(screen.combat.get_enemy(enemy_id).hp == 80, "encounter data supplies the first enemy HP"):
		return

	screen.session.hard_drop()
	if not _expect(screen.combat.get_enemy(enemy_id).attack_counter == 4, "locking a piece advances the real enemy attack counter"):
		return
	if not _expect(screen.gravity_timer.is_stopped() == false, "battle gravity timer starts with the encounter"):
		return

	for enemy in screen.combat.enemies.duplicate():
		screen.combat.damage_enemy(enemy.enemy_id, 9999)
	if not _expect(screen.encounter.encounter_index == 1 and screen.combat.enemies.size() == 2, "defeating the first formation loads the elite encounter"):
		return
	if not _expect(not screen.battle_finished, "intermediate wave victory does not end the campaign"):
		return
	for enemy in screen.combat.enemies.duplicate():
		screen.combat.damage_enemy(enemy.enemy_id, 9999)
	if not _expect(screen.encounter.encounter_index == 2 and screen.combat.enemies.size() == 2, "defeating the elite formation loads the boss encounter"):
		return
	for enemy in screen.combat.enemies.duplicate():
		screen.combat.damage_enemy(enemy.enemy_id, 9999)
	if not _expect(screen.battle_finished and screen.battle_result == "VICTORY", "defeating the final boss ends the campaign as victory"):
		return
	if not _expect(screen.gravity_timer.is_stopped(), "victory stops Tetris gravity"):
		return

	screen.queue_free()
	print("Tertistopia battle screen checks passed.")
	quit(0)
