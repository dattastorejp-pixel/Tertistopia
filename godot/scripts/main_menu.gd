extends Control

@onready var start_button: Button = $CenterContainer/Content/MenuButtons/StartButton
@onready var meta_button: Button = $CenterContainer/Content/MenuButtons/MetaUpgradeButton
@onready var settings_button: Button = $CenterContainer/Content/MenuButtons/SettingsButton
@onready var exit_button: Button = $CenterContainer/Content/MenuButtons/ExitButton


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	meta_button.pressed.connect(_on_meta_upgrade_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	start_button.grab_focus()


func _on_start_pressed() -> void:
	_change_scene("res://scenes/tetris_game.tscn")


func _on_meta_upgrade_pressed() -> void:
	_change_scene("res://scenes/meta_upgrade_shell.tscn")


func _on_settings_pressed() -> void:
	_change_scene("res://scenes/settings_shell.tscn")


func _on_exit_pressed() -> void:
	get_tree().quit()


func _change_scene(scene_path: String) -> void:
	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Could not open scene '%s'. Error: %s" % [scene_path, error])
