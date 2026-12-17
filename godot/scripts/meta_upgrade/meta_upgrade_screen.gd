extends Control

const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")

var active_branch: String = "hub"
var selected_node: Dictionary = {}
var node_buttons: Array[Button] = []

var background: ColorRect
var branch_tabs: HBoxContainer
var node_list: VBoxContainer
var detail_title: Label
var detail_kind: Label
var detail_effect: Label
var detail_hint: Label
var branch_title: Label
var branch_subtitle: Label
var branch_count_label: Label
var tree_scroll: ScrollContainer


func _ready() -> void:
	_build_interface()
	_show_branch("hub")


func _build_interface() -> void:
	background = ColorRect.new()
	background.color = Color("#100B1B")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	root.add_theme_constant_override("margin_left", 24)
	root.add_theme_constant_override("margin_right", 24)
	root.add_theme_constant_override("margin_top", 18)
	root.add_theme_constant_override("margin_bottom", 18)
	add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 54
	root.add_child(header)

	var back := Button.new()
	back.text = "‹  BACK"
	back.custom_minimum_size = Vector2(132, 48)
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)

	var heading := Label.new()
	heading.text = "META UPGRADE"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("#E9DDFB"))
	header.add_child(heading)

	var spacer := Control.new()
	spacer.custom_minimum_size.x = 132
	header.add_child(spacer)

	branch_tabs = HBoxContainer.new()
	branch_tabs.custom_minimum_size.y = 48
	branch_tabs.add_theme_constant_override("separation", 8)
	root.add_child(branch_tabs)
	for branch_id in Catalogue.get_branch_ids():
		var branch: Dictionary = Catalogue.get_branch(branch_id)
		var tab := Button.new()
		tab.text = str(branch.get("title", branch_id.to_upper()))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 44
		tab.pressed.connect(_show_branch.bind(branch_id))
		branch_tabs.add_child(tab)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	root.add_child(content)

	var tree_panel := PanelContainer.new()
	tree_panel.custom_minimum_size.x = 430
	tree_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tree_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree_panel.add_theme_stylebox_override("panel", _panel_style(Color("#1B142B")))
	content.add_child(tree_panel)

	var tree_column := VBoxContainer.new()
	tree_column.add_theme_constant_override("separation", 8)
	tree_panel.add_child(tree_column)

	branch_title = Label.new()
	branch_title.add_theme_font_size_override("font_size", 22)
	branch_title.add_theme_color_override("font_color", Color("#E9DDFB"))
	tree_column.add_child(branch_title)

	branch_subtitle = Label.new()
	branch_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	branch_subtitle.add_theme_color_override("font_color", Color("#B7ABC9"))
	tree_column.add_child(branch_subtitle)

	branch_count_label = Label.new()
	branch_count_label.add_theme_font_size_override("font_size", 14)
	branch_count_label.add_theme_color_override("font_color", Color("#D6B56E"))
	tree_column.add_child(branch_count_label)

	var divider := HSeparator.new()
	tree_column.add_child(divider)

	tree_scroll = ScrollContainer.new()
	tree_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tree_column.add_child(tree_scroll)

	node_list = VBoxContainer.new()
	node_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node_list.add_theme_constant_override("separation", 7)
	tree_scroll.add_child(node_list)

	var detail_panel := PanelContainer.new()
	detail_panel.custom_minimum_size.x = 360
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.add_theme_stylebox_override("panel", _panel_style(Color("#211832")))
	content.add_child(detail_panel)

	var detail_column := VBoxContainer.new()
	detail_column.add_theme_constant_override("separation", 16)
	detail_panel.add_child(detail_column)

	var eyebrow := Label.new()
	eyebrow.text = "NODE DETAILS"
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color("#B6A3D5"))
	detail_column.add_child(eyebrow)

	detail_title = Label.new()
	detail_title.text = "Select an upgrade"
	detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_title.add_theme_font_size_override("font_size", 30)
	detail_title.add_theme_color_override("font_color", Color("#F4EBDD"))
	detail_column.add_child(detail_title)

	detail_kind = Label.new()
	detail_kind.add_theme_font_size_override("font_size", 16)
	detail_kind.add_theme_color_override("font_color", Color("#D6B56E"))
	detail_column.add_child(detail_kind)

	var line := HSeparator.new()
	detail_column.add_child(line)

	detail_effect = Label.new()
	detail_effect.text = "Choose a node from the tree to inspect its approved effect."
	detail_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_effect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_effect.add_theme_font_size_override("font_size", 20)
	detail_effect.add_theme_color_override("font_color", Color("#E0D8EA"))
	detail_column.add_child(detail_effect)

	detail_hint = Label.new()
	detail_hint.text = "PURCHASING NOT CONNECTED\nCosts and ownership will be added in a later phase."
	detail_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_hint.add_theme_font_size_override("font_size", 15)
	detail_hint.add_theme_color_override("font_color", Color("#A99AB9"))
	detail_column.add_child(detail_hint)


func _show_branch(branch_id: String) -> void:
	active_branch = branch_id
	var branch: Dictionary = Catalogue.get_branch(branch_id)
	if branch.is_empty():
		return
	branch_title.text = str(branch.get("title", ""))
	branch_subtitle.text = str(branch.get("subtitle", ""))
	var ordered_nodes: Array[Dictionary] = Catalogue.get_ordered_nodes(branch_id)
	var fork_nodes: Array[Dictionary] = Catalogue.get_fork(branch_id)
	var pending_count := 0
	for node in ordered_nodes + fork_nodes:
		if str(node.get("kind", "")) == "Design pending":
			pending_count += 1
	var total_count := Catalogue.get_total_node_count(branch_id)
	if branch_id == "hub":
		branch_count_label.text = "%d NODE POSITIONS  •  %d DEFINED  •  %d DESIGN PENDING" % [total_count, total_count - pending_count, pending_count]
	else:
		branch_count_label.text = "%d NODE POSITIONS  •  %d POST-KEYSTONE (FORK INCLUDED)  •  %d DESIGN PENDING" % [total_count, Catalogue.get_post_keystone_target(branch_id), pending_count]
	_clear_children(node_list)
	node_buttons.clear()
	selected_node.clear()

	if branch_id == "hub":
		_add_section_label("ONE-TIME CORE UPGRADES")
		for node in Catalogue.get_ordered_nodes(branch_id):
			_add_node_button(node, branch.get("color", Color.WHITE))
	else:
		var before: Array = branch.get("before", [])
		var ordered: Array[Dictionary] = Catalogue.get_ordered_nodes(branch_id)
		for i in range(ordered.size()):
			var node: Dictionary = ordered[i]
			if i == before.size():
				_add_connector("↓  GRAND KEYSTONE GATEWAY")
			_add_node_button(node, branch.get("color", Color.WHITE))
		_add_connector("↓  SPECIALIZATION FORK")
		var fork_label := Label.new()
		fork_label.text = "CHOOSE ONE PATH"
		fork_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fork_label.add_theme_color_override("font_color", Color("#D6B56E"))
		node_list.add_child(fork_label)
		for node in Catalogue.get_fork(branch_id):
			_add_node_button(node, branch.get("color", Color.WHITE))
		_add_section_label("Specializations are mutually exclusive.")
		_add_section_label("The competing path is locked after choosing a specialization.")

	if not node_buttons.is_empty():
		_select_node(node_buttons[0].get_meta("node_data"))


func _add_node_button(node: Dictionary, accent: Color) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 62)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = str(node.get("name", "Unknown")) + "\n" + str(node.get("kind", "Upgrade"))
	button.add_theme_font_size_override("font_size", 17)
	var is_pending := str(node.get("kind", "")) == "Design pending"
	button.add_theme_color_override("font_color", Color("#C4B9D0") if is_pending else Color("#F0E8F8"))
	var node_accent := Color("#655A70") if is_pending else accent
	button.add_theme_stylebox_override("normal", _panel_style(Color("#211B2A") if is_pending else Color("#29203A"), node_accent))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#30263B") if is_pending else Color("#38294D"), node_accent))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#3A2E49") if is_pending else Color("#46315F"), node_accent))
	button.set_meta("node_data", node)
	button.pressed.connect(_select_node.bind(node))
	node_list.add_child(button)
	node_buttons.append(button)


func _add_connector(text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("#C7B5DE"))
	node_list.add_child(label)


func _add_section_label(text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("#A99AB9"))
	node_list.add_child(label)


func _select_node(node: Dictionary) -> void:
	selected_node = node.duplicate(true)
	detail_title.text = str(node.get("name", "Unknown Upgrade"))
	detail_kind.text = str(node.get("kind", "Upgrade"))
	detail_effect.text = str(node.get("effect", "No effect description available."))


func _panel_style(fill: Color, border: Color = Color("#49365F")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _clear_children(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _on_back_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Could not return to main menu. Error: %s" % error)
