extends Control

@export var screen_title: String = "Not Implemented"
@export_multiline var screen_description: String = "This screen is a navigation placeholder."

@onready var title_label: Label = $CenterContainer/Content/TitleLabel
@onready var description_label: Label = $CenterContainer/Content/DescriptionLabel
@onready var back_button: Button = $CenterContainer/Content/BackButton


func _ready() -> void:
	title_label.text = screen_title
	description_label.text = screen_description
	back_button.pressed.connect(_on_back_pressed)
	back_button.grab_focus()


func _on_back_pressed() -> void:
	var error: Error = get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Could not return to main menu. Error: %s" % error)
