extends Control

const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")
const TreeCanvas = preload("res://scripts/meta_upgrade/meta_upgrade_tree_canvas.gd")

const BRANCH_COLORS := {
	"hub": Color("#D8CBB0"),
	"tides": Color("#4CC9D8"),
	"tempest": Color("#7AA6FF"),
	"ember": Color("#FF7A45"),
	"verdant": Color("#6FD672")
}

var tree_canvas: MetaUpgradeTreeCanvas
var tree_diagnostic: Label
var search_field: LineEdit
var detail_title: Label
var detail_type: Label
var detail_branch: Label
var detail_effect: Label
var detail_prerequisites: Label
var detail_status: Label
var selected_node: Dictionary = {}


func _ready() -> void:
	_build_interface()
	_initialize_tree()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#090711")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 48
	root.add_child(header)

	var back := Button.new()
	back.text = "‹ BACK"
	back.custom_minimum_size = Vector2(104, 42)
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)

	var heading := Label.new()
	heading.text = "META PASSIVE TREE"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 25)
	heading.add_theme_color_override("font_color", Color("#F0E7D6"))
	header.add_child(heading)

	var zoom_hint := Label.new()
	zoom_hint.text = "DRAG  •  PINCH TO ZOOM"
	zoom_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	zoom_hint.add_theme_font_size_override("font_size", 13)
	zoom_hint.add_theme_color_override("font_color", Color("#B6A9C4"))
	header.add_child(zoom_hint)

	var navigation := HBoxContainer.new()
	navigation.custom_minimum_size.y = 42
	navigation.add_theme_constant_override("separation", 6)
	root.add_child(navigation)
	for branch_id in Catalogue.get_branch_ids():
		var branch: Dictionary = Catalogue.get_branch(branch_id)
		var branch_button := Button.new()
		branch_button.text = "✦ " + str(branch.get("title", branch_id.to_upper()))
		branch_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		branch_button.custom_minimum_size.y = 38
		branch_button.add_theme_color_override("font_color", BRANCH_COLORS.get(branch_id, Color.WHITE))
		branch_button.pressed.connect(_focus_branch.bind(branch_id))
		navigation.add_child(branch_button)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	root.add_child(content)

	var map_column := VBoxContainer.new()
	map_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_column.add_theme_constant_override("separation", 6)
	content.add_child(map_column)

	var map_toolbar := HBoxContainer.new()
	map_column.add_child(map_toolbar)

	search_field = LineEdit.new()
	search_field.placeholder_text = "Search all 298 upgrades…"
	search_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_field.custom_minimum_size.y = 38
	search_field.text_submitted.connect(_on_search_submitted)
	map_toolbar.add_child(search_field)

	var search_button := Button.new()
	search_button.text = "FIND"
	search_button.custom_minimum_size = Vector2(76, 38)
	search_button.pressed.connect(_on_search_pressed)
	map_toolbar.add_child(search_button)

	var map_frame := PanelContainer.new()
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.add_theme_stylebox_override("panel", _panel_style(Color("#0C0913"), Color("#40334F")))
	map_column.add_child(map_frame)

	# Use an explicit full-rect host so the canvas receives the map frame's
	# final dimensions. Keep diagnostics outside the CanvasItem draw callback.
	var map_view := Control.new()
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.add_child(map_view)

	tree_canvas = TreeCanvas.new()
	tree_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tree_canvas.node_selected.connect(_on_node_selected)
	map_view.add_child(tree_canvas)

	tree_diagnostic = Label.new()
	tree_diagnostic.position = Vector2(12, 8)
	tree_diagnostic.size = Vector2(720, 72)
	tree_diagnostic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tree_diagnostic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tree_diagnostic.z_index = 10
	tree_diagnostic.add_theme_font_size_override("font_size", 16)
	tree_diagnostic.add_theme_color_override("font_color", Color("#FFF0BD"))
	tree_diagnostic.add_theme_color_override("font_shadow_color", Color("#000000"))
	tree_diagnostic.add_theme_constant_override("shadow_offset_x", 1)
	tree_diagnostic.add_theme_constant_override("shadow_offset_y", 1)
	tree_diagnostic.text = "TREE VIEW INITIALIZING"
	map_view.add_child(tree_diagnostic)

	var details := PanelContainer.new()
	details.custom_minimum_size.x = 270
	details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_theme_stylebox_override("panel", _panel_style(Color("#171220"), Color("#57466B")))
	content.add_child(details)

	var detail_column := VBoxContainer.new()
	detail_column.add_theme_constant_override("separation", 12)
	details.add_child(detail_column)

	var eyebrow := Label.new()
	eyebrow.text = "PASSIVE NODE"
	eyebrow.add_theme_font_size_override("font_size", 13)
	eyebrow.add_theme_color_override("font_color", Color("#B8A6CF"))
	detail_column.add_child(eyebrow)

	detail_title = Label.new()
	detail_title.text = "Select a node"
	detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_title.add_theme_font_size_override("font_size", 24)
	detail_title.add_theme_color_override("font_color", Color("#F2E8D8"))
	detail_column.add_child(detail_title)

	detail_type = Label.new()
	detail_type.add_theme_font_size_override("font_size", 14)
	detail_type.add_theme_color_override("font_color", Color("#D6B56E"))
	detail_column.add_child(detail_type)

	detail_branch = Label.new()
	detail_branch.add_theme_font_size_override("font_size", 13)
	detail_branch.add_theme_color_override("font_color", Color("#BDB2C9"))
	detail_column.add_child(detail_branch)

	var separator := HSeparator.new()
	detail_column.add_child(separator)

	detail_effect = Label.new()
	detail_effect.text = "Tap any circular node to inspect its upgrade."
	detail_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_effect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_effect.add_theme_font_size_override("font_size", 17)
	detail_effect.add_theme_color_override("font_color", Color("#E0D8EA"))
	detail_column.add_child(detail_effect)

	detail_prerequisites = Label.new()
	detail_prerequisites.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_prerequisites.add_theme_font_size_override("font_size", 13)
	detail_prerequisites.add_theme_color_override("font_color", Color("#A99DB7"))
	detail_column.add_child(detail_prerequisites)

	detail_status = Label.new()
	detail_status.text = "CATALOGUE VIEW  •  PURCHASES NOT ENABLED"
	detail_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_status.add_theme_font_size_override("font_size", 12)
	detail_status.add_theme_color_override("font_color", Color("#D6B56E"))
	detail_column.add_child(detail_status)


func _initialize_tree() -> void:
	await get_tree().process_frame
	var nodes := Catalogue.get_all_nodes()
	tree_canvas.set_catalogue(nodes)
	tree_diagnostic.text = "CATALOGUE %d | CANVAS %s | VISIBLE %s" % [nodes.size(), str(tree_canvas.size), str(tree_canvas.is_visible_in_tree())]
	await get_tree().process_frame
	var diagnostics: Dictionary = tree_canvas.get_runtime_diagnostics()
	var load_errors := Catalogue.get_load_errors()
	var diagnostic_text := "CATALOGUE %d | POSITIONS %d | CANVAS %s | VISIBLE %s" % [
		int(diagnostics.get("catalogue", 0)),
		int(diagnostics.get("positions", 0)),
		str(diagnostics.get("canvas_size", Vector2.ZERO)),
		str(tree_canvas.is_visible_in_tree())
	]
	if not load_errors.is_empty():
		diagnostic_text += "\\nCATALOGUE LOAD ERROR: " + "; ".join(load_errors)
	elif nodes.is_empty():
		diagnostic_text += "\\nCATALOGUE LOAD ERROR: No catalogue rows were loaded."
	tree_diagnostic.text = diagnostic_text
	if not nodes.is_empty():
		_on_node_selected(nodes[0])


func _focus_branch(branch_id: String) -> void:
	var candidates: Array[Dictionary] = []
	if branch_id == "hub":
		candidates = Catalogue.get_ordered_nodes("hub")
	else:
		candidates = Catalogue.get_before_nodes(branch_id)
		if candidates.is_empty():
			var keystone := Catalogue.get_keystone(branch_id)
			if not keystone.is_empty():
				candidates.append(keystone)
	if candidates.is_empty():
		return
	var node_id := str(candidates[0].get("id", ""))
	tree_canvas.focus_node(node_id)
	tree_canvas.set_selected_node(node_id)
	_on_node_selected(candidates[0])


func _on_search_submitted(_query: String) -> void:
	_on_search_pressed()


func _on_search_pressed() -> void:
	var query := search_field.text.strip_edges().to_lower()
	if query.is_empty():
		return
	for node in Catalogue.get_all_nodes():
		var node_name := str(node.get("name", "")).to_lower()
		var node_id := str(node.get("id", "")).to_lower()
		if node_name.contains(query) or node_id.contains(query):
			tree_canvas.focus_node(node_id)
			tree_canvas.set_selected_node(node_id)
			_on_node_selected(node)
			return
	detail_title.text = "No matching node"
	detail_type.text = "SEARCH"
	detail_effect.text = "No upgrade name or ID matched “%s”." % search_field.text
	detail_prerequisites.text = ""


func _on_node_selected(node: Dictionary) -> void:
	selected_node = node.duplicate(true)
	detail_title.text = str(node.get("name", "Unknown Upgrade"))
	detail_type.text = str(node.get("node_type", "Upgrade")).to_upper()
	var branch_id := str(node.get("branch", ""))
	var ui_branch := "hub" if branch_id == "central_hub" else branch_id
	var branch: Dictionary = Catalogue.get_branch(ui_branch)
	detail_branch.text = str(branch.get("title", ui_branch.to_upper()))
	detail_effect.text = str(node.get("effect", "No effect description available."))
	var prerequisite_names: Array[String] = []
	for prerequisite_id in node.get("prerequisite_ids", []):
		if str(prerequisite_id) == "TBD (Central Hub)":
			prerequisite_names.append("Central Hub connection pending design resolution")
		else:
			var prerequisite := Catalogue.get_node(str(prerequisite_id))
			prerequisite_names.append(str(prerequisite.get("name", prerequisite_id)))
	if prerequisite_names.is_empty():
		detail_prerequisites.text = "PREREQUISITES\nNo prerequisite recorded."
	else:
		detail_prerequisites.text = "PREREQUISITES\n" + "\n".join(prerequisite_names)
	var status := str(node.get("design_status", ""))
	if ["proposed", "provisional"].has(status):
		detail_status.text = "DESIGN STATUS: %s  •  NOT FINALIZED" % status.to_upper()
	else:
		detail_status.text = "CATALOGUE VIEW  •  PURCHASES NOT ENABLED"


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _on_back_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Could not return to main menu. Error: %s" % error)
