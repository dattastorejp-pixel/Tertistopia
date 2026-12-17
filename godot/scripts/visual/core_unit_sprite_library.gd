extends RefCounted
class_name CoreUnitSpriteLibrary

const PACK_PATH := "res://assets/packs/core_unit_sprite_pack.zip"
const SHEET_PATHS := {
	"adventurer": "godot/assets/sprites/adventurer_sheet.png",
	"yard_wisp": "godot/assets/sprites/yard_wisp_sheet.png",
	"stone_trainee": "godot/assets/sprites/stone_trainee_sheet.png",
	"elite_warden": "godot/assets/sprites/elite_warden_sheet.png",
	"gate_champion": "godot/assets/sprites/gate_champion_sheet.png",
	"gate_sovereign": "godot/assets/sprites/gate_sovereign_sheet.png",
}
const ANIMATIONS := [
	{"name": "idle", "row": 0, "count": 8, "speed": 8.0, "loop": true},
	{"name": "attack", "row": 1, "count": 8, "speed": 12.0, "loop": false},
	{"name": "hurt", "row": 2, "count": 4, "speed": 10.0, "loop": false},
	{"name": "die", "row": 3, "count": 8, "speed": 10.0, "loop": false},
]
const FRAME_SIZE := 64


static func load_core_frames() -> Dictionary:
	var archive := ZIPReader.new()
	var open_error: Error = archive.open(PACK_PATH)
	if open_error != OK:
		push_error("Could not open the core-unit sprite pack: %s" % PACK_PATH)
		return {}

	var frames_by_key: Dictionary = {}
	for unit_key in SHEET_PATHS.keys():
		var png_bytes: PackedByteArray = archive.read_file(SHEET_PATHS[unit_key])
		if png_bytes.is_empty():
			push_error("Missing core-unit sprite sheet in pack: %s" % SHEET_PATHS[unit_key])
			continue

		var image := Image.new()
		var image_error: Error = image.load_png_from_buffer(png_bytes)
		if image_error != OK:
			push_error("Could not decode core-unit sprite sheet: %s" % unit_key)
			continue

		if image.get_width() != 512 or image.get_height() != 256:
			push_error("Unexpected sprite-sheet dimensions for core unit: %s" % unit_key)
			continue

		var texture := ImageTexture.create_from_image(image)
		frames_by_key[unit_key] = _build_sprite_frames(texture)

	archive.close()
	return frames_by_key


static func _build_sprite_frames(sheet: Texture2D) -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	if sprite_frames.has_animation("default"):
		sprite_frames.remove_animation("default")

	for animation_data: Dictionary in ANIMATIONS:
		var animation_name := StringName(animation_data["name"])
		sprite_frames.add_animation(animation_name)
		sprite_frames.set_animation_loop(animation_name, bool(animation_data["loop"]))
		sprite_frames.set_animation_speed(animation_name, float(animation_data["speed"]))

		for frame_index in range(int(animation_data["count"])):
			var atlas_texture := AtlasTexture.new()
			atlas_texture.atlas = sheet
			atlas_texture.region = Rect2(
				frame_index * FRAME_SIZE,
				int(animation_data["row"]) * FRAME_SIZE,
				FRAME_SIZE,
				FRAME_SIZE
			)
			sprite_frames.add_frame(animation_name, atlas_texture)

	return sprite_frames
