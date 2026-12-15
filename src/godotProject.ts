export interface GodotFile {
  path: string;
  name: string;
  category: 'config' | 'scene' | 'script' | 'asset' | 'resource';
  language?: string;
  content: string;
  description: string;
}

export const GODOT_PROJECT_FILES: GodotFile[] = [
  {
    path: 'project.godot',
    name: 'project.godot',
    category: 'config',
    language: 'ini',
    description: 'Godot 4.3 project configuration file. Configured for Android landscape (1280x720), canvas_items stretch mode, and neon dark clear color.',
    content: `; Engine configuration file.
; It's best edited using the editor UI and not directly,
; since the parameters that go here are all obvious.

[application]

config/name="Tetristopia"
run/main_scene="res://scenes/main_menu.tscn"
config/features=PackedStringArray("4.3", "Forward Plus")
config/icon="res://icon.svg"

[display]

window/size/viewport_width=1280
window/size/viewport_height=720
window/size/window_width_override=1280
window/size/window_height_override=720
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"

[internationalization]

locale/fallback="en"

[rendering]

renderer/rendering_method="forward_plus"
environment/defaults/default_clear_color=Color(0.05, 0.05, 0.1, 1)
`
  },
  {
    path: 'scenes/main_menu.tscn',
    name: 'main_menu.tscn',
    category: 'scene',
    language: 'ini',
    description: 'Main Menu scene containing Title "Tetristopia" and 4 buttons: Start, Meta uograde, Setting, Exit with neon cyan & magenta glowing UI theme.',
    content: `[gd_scene load_steps=3 format=3 uid="uid://b8m2n4k6p8q1x"]

[ext_resource type="Script" path="res://scripts/main_menu.gd" id="1_script"]

[node name="MainMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_script")

[node name="Background" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
color = Color(0.0470588, 0.0470588, 0.0980392, 1)

[node name="GridAccent" type="Control" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2

[node name="MarginContainer" type="MarginContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme_override_constants/margin_left = 80
theme_override_constants/margin_top = 50
theme_override_constants/margin_right = 80
theme_override_constants/margin_bottom = 50

[node name="VBoxContainer" type="VBoxContainer" parent="MarginContainer"]
layout_mode = 2
theme_override_constants/separation = 30
alignment = 1

[node name="Title" type="Label" parent="MarginContainer/VBoxContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0, 1, 1, 1)
theme_override_colors/font_shadow_color = Color(1, 0, 0.5, 0.6)
theme_override_constants/shadow_offset_x = 0
theme_override_constants/shadow_offset_y = 4
theme_override_font_sizes/font_size = 64
text = "Tetristopia"
horizontal_alignment = 1
vertical_alignment = 1

[node name="Subtitle" type="Label" parent="MarginContainer/VBoxContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0.7, 0.7, 0.9, 1)
theme_override_font_sizes/font_size = 18
text = "GODOT 4.3 ANDROID LANDSCAPE STARTER"
horizontal_alignment = 1
vertical_alignment = 1

[node name="Spacer" type="Control" parent="MarginContainer/VBoxContainer"]
custom_minimum_size = Vector2(0, 20)
layout_mode = 2

[node name="MenuButtons" type="VBoxContainer" parent="MarginContainer/VBoxContainer"]
custom_minimum_size = Vector2(400, 0)
layout_mode = 2
size_flags_horizontal = 4
theme_override_constants/separation = 16

[node name="StartButton" type="Button" parent="MarginContainer/VBoxContainer/MenuButtons"]
custom_minimum_size = Vector2(0, 56)
layout_mode = 2
theme_override_colors/font_hover_color = Color(0, 1, 1, 1)
theme_override_colors/font_pressed_color = Color(0, 0.8, 0.8, 1)
theme_override_colors/font_color = Color(1, 1, 1, 1)
theme_override_font_sizes/font_size = 22
text = "Start"

[node name="MetaButton" type="Button" parent="MarginContainer/VBoxContainer/MenuButtons"]
custom_minimum_size = Vector2(0, 56)
layout_mode = 2
theme_override_colors/font_hover_color = Color(1, 0, 0.5, 1)
theme_override_colors/font_pressed_color = Color(0.8, 0, 0.4, 1)
theme_override_colors/font_color = Color(1, 1, 1, 1)
theme_override_font_sizes/font_size = 22
text = "Meta uograde"

[node name="SettingButton" type="Button" parent="MarginContainer/VBoxContainer/MenuButtons"]
custom_minimum_size = Vector2(0, 56)
layout_mode = 2
theme_override_colors/font_hover_color = Color(0, 1, 1, 1)
theme_override_colors/font_pressed_color = Color(0, 0.8, 0.8, 1)
theme_override_colors/font_color = Color(1, 1, 1, 1)
theme_override_font_sizes/font_size = 22
text = "Setting"

[node name="ExitButton" type="Button" parent="MarginContainer/VBoxContainer/MenuButtons"]
custom_minimum_size = Vector2(0, 56)
layout_mode = 2
theme_override_colors/font_hover_color = Color(1, 0.3, 0.3, 1)
theme_override_colors/font_pressed_color = Color(0.8, 0.2, 0.2, 1)
theme_override_colors/font_color = Color(1, 1, 1, 1)
theme_override_font_sizes/font_size = 22
text = "Exit"
`
  },
  {
    path: 'scripts/main_menu.gd',
    name: 'main_menu.gd',
    category: 'script',
    language: 'gdscript',
    description: 'GDScript controller for the Main Menu, connecting Start, Meta uograde, Setting, and Exit buttons to scene transitions and quit actions.',
    content: `extends Control

@onready var start_button: Button = $MarginContainer/VBoxContainer/MenuButtons/StartButton
@onready var meta_button: Button = $MarginContainer/VBoxContainer/MenuButtons/MetaButton
@onready var setting_button: Button = $MarginContainer/VBoxContainer/MenuButtons/SettingButton
@onready var exit_button: Button = $MarginContainer/VBoxContainer/MenuButtons/ExitButton

func _ready() -> void:
	# Connect signals safely in Godot 4 style
	start_button.pressed.connect(_on_start_pressed)
	meta_button.pressed.connect(_on_meta_uograde_pressed)
	setting_button.pressed.connect(_on_setting_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	
	# Grab focus for gamepad / mobile accessibility
	start_button.grab_focus()
	
	print("Tetristopia Main Menu initialized successfully.")

func _on_start_pressed() -> void:
	print("Transitioning to Start scene...")
	var err = get_tree().change_scene_to_file("res://scenes/game.tscn")
	if err != OK:
		push_error("Failed to load game scene: %s" % err)

func _on_meta_uograde_pressed() -> void:
	print("Transitioning to Meta uograde scene...")
	var err = get_tree().change_scene_to_file("res://scenes/meta_upgrade.tscn")
	if err != OK:
		push_error("Failed to load meta upgrade scene: %s" % err)

func _on_setting_pressed() -> void:
	print("Transitioning to Settings scene...")
	var err = get_tree().change_scene_to_file("res://scenes/settings.tscn")
	if err != OK:
		push_error("Failed to load settings scene: %s" % err)

func _on_exit_pressed() -> void:
	print("Exiting application...")
	get_tree().quit()
`
  },
  {
    path: 'scenes/game.tscn',
    name: 'game.tscn',
    category: 'scene',
    language: 'ini',
    description: 'Placeholder scene for Start action with a back button returning to the main menu.',
    content: `[gd_scene load_steps=3 format=3 uid="uid://d3k5m7n9p2q4r"]

[ext_resource type="Script" path="res://scripts/placeholder_scene.gd" id="1_placeholder"]

[node name="GameScene" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_placeholder")
scene_title = "Start (Gameplay Placeholder)"

[node name="Background" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
color = Color(0.0470588, 0.0470588, 0.0980392, 1)

[node name="CenterContainer" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -300.0
offset_top = -150.0
offset_right = 300.0
offset_bottom = 150.0
grow_horizontal = 2
grow_vertical = 2
theme_override_constants/separation = 20
alignment = 1

[node name="TitleLabel" type="Label" parent="CenterContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0, 1, 1, 1)
theme_override_font_sizes/font_size = 36
text = "Start Scene (Gameplay)"
horizontal_alignment = 1

[node name="DescLabel" type="Label" parent="CenterContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0.7, 0.7, 0.9, 1)
theme_override_font_sizes/font_size = 18
text = "Ready for your Tetris gameplay implementation!"
horizontal_alignment = 1

[node name="Spacer" type="Control" parent="CenterContainer"]
custom_minimum_size = Vector2(0, 20)
layout_mode = 2

[node name="BackButton" type="Button" parent="CenterContainer"]
custom_minimum_size = Vector2(200, 50)
layout_mode = 2
size_flags_horizontal = 4
theme_override_font_sizes/font_size = 20
text = "Back to Menu"
`
  },
  {
    path: 'scenes/meta_upgrade.tscn',
    name: 'meta_upgrade.tscn',
    category: 'scene',
    language: 'ini',
    description: 'Placeholder scene for Meta uograde action with a back button.',
    content: `[gd_scene load_steps=3 format=3 uid="uid://e4l6n8p1q3s5t"]

[ext_resource type="Script" path="res://scripts/placeholder_scene.gd" id="1_placeholder"]

[node name="MetaUpgradeScene" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_placeholder")
scene_title = "Meta uograde"

[node name="Background" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
color = Color(0.0470588, 0.0470588, 0.0980392, 1)

[node name="CenterContainer" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -300.0
offset_top = -150.0
offset_right = 300.0
offset_bottom = 150.0
grow_horizontal = 2
grow_vertical = 2
theme_override_constants/separation = 20
alignment = 1

[node name="TitleLabel" type="Label" parent="CenterContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(1, 0, 0.5, 1)
theme_override_font_sizes/font_size = 36
text = "Meta uograde Menu"
horizontal_alignment = 1

[node name="DescLabel" type="Label" parent="CenterContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0.7, 0.7, 0.9, 1)
theme_override_font_sizes/font_size = 18
text = "Placeholder for persistent upgrades and unlocks."
horizontal_alignment = 1

[node name="Spacer" type="Control" parent="CenterContainer"]
custom_minimum_size = Vector2(0, 20)
layout_mode = 2

[node name="BackButton" type="Button" parent="CenterContainer"]
custom_minimum_size = Vector2(200, 50)
layout_mode = 2
size_flags_horizontal = 4
theme_override_font_sizes/font_size = 20
text = "Back to Menu"
`
  },
  {
    path: 'scenes/settings.tscn',
    name: 'settings.tscn',
    category: 'scene',
    language: 'ini',
    description: 'Placeholder scene for Setting action with a back button and audio/graphics options.',
    content: `[gd_scene load_steps=3 format=3 uid="uid://f5m7p9q2r4t6u"]

[ext_resource type="Script" path="res://scripts/placeholder_scene.gd" id="1_placeholder"]

[node name="SettingsScene" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_placeholder")
scene_title = "Setting"

[node name="Background" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
color = Color(0.0470588, 0.0470588, 0.0980392, 1)

[node name="CenterContainer" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -300.0
offset_top = -180.0
offset_right = 300.0
offset_bottom = 180.0
grow_horizontal = 2
grow_vertical = 2
theme_override_constants/separation = 20
alignment = 1

[node name="TitleLabel" type="Label" parent="CenterContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0, 1, 1, 1)
theme_override_font_sizes/font_size = 36
text = "Setting"
horizontal_alignment = 1

[node name="DescLabel" type="Label" parent="CenterContainer"]
layout_mode = 2
theme_override_colors/font_color = Color(0.7, 0.7, 0.9, 1)
theme_override_font_sizes/font_size = 18
text = "Audio volume, touch sensitivity, and neon effects."
horizontal_alignment = 1

[node name="Spacer" type="Control" parent="CenterContainer"]
custom_minimum_size = Vector2(0, 20)
layout_mode = 2

[node name="BackButton" type="Button" parent="CenterContainer"]
custom_minimum_size = Vector2(200, 50)
layout_mode = 2
size_flags_horizontal = 4
theme_override_font_sizes/font_size = 20
text = "Back to Menu"
`
  },
  {
    path: 'scripts/placeholder_scene.gd',
    name: 'placeholder_scene.gd',
    category: 'script',
    language: 'gdscript',
    description: 'Shared GDScript for placeholder sub-scenes enabling one-click return to the main menu.',
    content: `extends Control

@export var scene_title: String = "Placeholder"
@onready var back_button: Button = $CenterContainer/BackButton

func _ready() -> void:
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
		back_button.grab_focus()
	print("%s scene loaded." % scene_title)

func _on_back_pressed() -> void:
	print("Returning to Main Menu...")
	var err = get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if err != OK:
		push_error("Failed to return to main menu: %s" % err)
`
  },
  {
    path: 'default_bus_layout.tres',
    name: 'default_bus_layout.tres',
    category: 'resource',
    language: 'ini',
    description: 'Godot 4 audio bus layout configuration.',
    content: `[gd_resource type="AudioBusLayout" format=3 uid="uid://c6n8p2q4r6t8v"]

[audio_bus_layout]
bus/0/name = &"Master"
bus/0/solo = false
bus/0/mute = false
bus/0/bypass_fx = false
bus/0/volume_db = 0.0
bus/0/send = &""
`
  },
  {
    path: 'icon.svg',
    name: 'icon.svg',
    category: 'asset',
    language: 'xml',
    description: 'Godot 4 project icon featuring neon cyan and magenta styling.',
    content: `<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
  <rect width="128" height="128" rx="24" fill="#0c0c19"/>
  <rect x="16" y="16" width="96" height="96" rx="16" fill="none" stroke="#00ffff" stroke-width="4"/>
  <path d="M40 44h48M64 44v40" stroke="#ff007f" stroke-width="8" stroke-linecap="round"/>
</svg>
`
  }
];

export const ANDROID_EXPORT_GUIDE = `# Android Export Guide for Tetristopia (Godot 4.3)

Follow these steps to export and test your Tetristopia starter project on an Android device in landscape mode.

## 1. Prerequisites
1. Download and install **Godot Engine 4.3 (or 4.x)** on your PC/Mac.
2. Install **Android Studio** and set up the **Android SDK** and **Java Development Kit (JDK)**.
3. In Godot, go to **Editor -> Manage Export Templates** and install the matching 4.3 export templates.

## 2. Configure Android Export Presets
1. Open the project in Godot 4.3.
2. Go to **Project -> Export...**
3. Click **Add...** and select **Android**.
4. Configure the export settings:
   - **Landscape Only**: Under **Screen -> Orientation**, select **Landscape**.
   - **Package -> Unique Name**: e.g., \`com.yourname.tetristopia\`.
   - **Signing**: Configure your debug keystore for local testing.
5. Click **Export Project** or **One-Click Deploy** when your Android device is connected via USB debugging.

## 3. Project Configuration Highlights
- **project.godot** is pre-configured with landscape viewport width (1280) and height (720), canvas_items stretch mode, and keep aspect ratio.
- The UI uses anchored Control nodes with responsive scaling suitable for mobile touch screens.
`;
