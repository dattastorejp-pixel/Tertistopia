extends Control
class_name MetaUpgradeTreeCanvas

signal node_selected(node: Dictionary)

const HUB_CENTER := Vector2.ZERO
const TreeLayout = preload("res://scripts/meta_upgrade/meta_upgrade_tree_layout.gd")
const Catalogue = preload("res://scripts/meta_upgrade/meta_upgrade_catalogue.gd")

const BRANCH_ANGLES := {
	"tides": -3.0 * PI / 4.0,
	"tempest": -PI / 4.0,
	"ember": PI / 4.0,
	"verdant": 3.0 * PI / 4.0
}
const BRANCH_COLORS := {
	"hub": Color("#D8CBB0"),
	"tides": Color("#4CC9D8"),
	"tempest": Color("#7AA6FF"),
	"ember": Color("#FF7A45"),
	"verdant": Color("#6FD672")
}
const BACKGROUND := Color("#090711")
const PATH_DIM := Color("#51485F")
const NODE_FILL := Color("#171321")
const NODE_LOCKED := Color("#211D2A")

var _nodes: Array[Dictionary] = []
var _nodes_by_id: Dictionary = {}
var _positions: Dictionary = {}
var _depths: Dictionary = {}
var _edges: Array = []
var _clusters: Array = []
var _tbd_nodes: Array = []
var _highlight_chain: Dictionary = {}
var _layout_errors: Array = []
var _selected_id := ""
var _zoom := 0.32
const MIN_ZOOM := 0.08
const MAX_ZOOM := 3.0
var _offset := Vector2.ZERO
var _camera_initialized := false
var _dragging := false
var _last_pointer := Vector2.ZERO
var _touches: Dictionary = {}
var _touch_starts: Dictionary = {}
var _pinch_distance := 0.0
var _pinch_zoom := 1.0
var _pinch_anchor := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and not _camera_initialized and is_inside_tree():
		call_deferred("_fit_initial_camera")


func set_catalogue(nodes: Array[Dictionary]) -> void:
	_nodes = nodes
	_nodes_by_id.clear()
	for node in _nodes:
		_nodes_by_id[str(node.get("id", ""))] = node
	_build_positions()
	_camera_initialized = false
	call_deferred("_fit_initial_camera")
	queue_redraw()


func focus_node(node_id: String) -> void:
	if not _positions.has(node_id):
		return
	_zoom = maxf(_zoom, 0.72)
	_offset = size * 0.5 - Vector2(_positions[node_id]) * _zoom
	queue_redraw()


func set_selected_node(node_id: String) -> void:
	_selected_id = node_id
	_build_highlight_chain(node_id)
	queue_redraw()


# Read by the parent screen-level overlay after the viewport has completed layout.
func get_runtime_diagnostics() -> Dictionary:
	return {
		"catalogue": _nodes.size(),
		"positions": _positions.size(),
		"canvas_size": size,
		"zoom": _zoom,
		"layout_errors": _layout_errors.duplicate()
	}


func _build_positions() -> void:
	var layout: Dictionary = TreeLayout.build_layout(_nodes)
	_positions = layout.get("positions", {})
	_depths = layout.get("depths", {})
	_edges = layout.get("edges", [])
	_clusters = layout.get("clusters", [])
	_tbd_nodes = layout.get("tbd_nodes", [])
	_layout_errors = layout.get("errors", [])
	if not _layout_errors.is_empty():
		for error in _layout_errors:
			push_error("Meta Upgrade tree layout: %s" % error)


func _fit_initial_camera() -> void:
	if _camera_initialized:
		return
	_fit_all_nodes()


func _fit_all_nodes() -> void:
	if _positions.is_empty() or size.x <= 0.0 or size.y <= 0.0:
		return
	var bounds := Rect2()
	var first := true
	for point_value in _positions.values():
		var point: Vector2 = point_value
		if first:
			bounds = Rect2(point, Vector2.ZERO)
			first = false
		else:
			bounds = bounds.expand(point)
	bounds = bounds.grow(100.0)
	var fit_x := size.x / maxf(bounds.size.x, 1.0)
	var fit_y := size.y / maxf(bounds.size.y, 1.0)
	_zoom = clampf(minf(fit_x, fit_y), MIN_ZOOM, 0.72)
	_offset = size * 0.5 - bounds.get_center() * _zoom
	_camera_initialized = true
	queue_redraw()


func _world_to_screen(point: Vector2) -> Vector2:
	return point * _zoom + _offset


func _screen_to_world(point: Vector2) -> Vector2:
	return (point - _offset) / _zoom


func _node_radius(node: Dictionary) -> float:
	var kind := str(node.get("node_type", ""))
	if kind == "Grand Keystone":
		return 19.0
	if kind == "Exclusive Fork":
		return 16.0
	if kind == "Repeatable":
		return 13.0
	if kind == "Single":
		return 10.0
	return 8.0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND, true)
	_draw_background_detail()
	_draw_atmosphere()
	_draw_cluster_halos()
	_draw_connections()
	_draw_nodes()
	_draw_runtime_diagnostics()


func _draw_background_detail() -> void:
	var grid_color := Color("#171322")
	var spacing := 72.0 * _zoom
	if spacing < 22.0:
		return
	var start_x := fposmod(_offset.x, spacing)
	var start_y := fposmod(_offset.y, spacing)
	var x := start_x
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), grid_color, 1.0)
		x += spacing
	var y := start_y
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), grid_color, 1.0)
		y += spacing


func _draw_atmosphere() -> void:
	var hub_screen := _world_to_screen(Vector2.ZERO)
	for world_radius in [280.0, 520.0, 760.0]:
		draw_arc(hub_screen, world_radius * _zoom, 0.0, TAU, 96, Color("#D8CBB0", 0.075), 1.0, true)
	var branch_axes := {
		"tides": -3.0 * PI / 4.0,
		"tempest": -PI / 4.0,
		"ember": PI / 4.0,
		"verdant": 3.0 * PI / 4.0
	}
	for branch_id in branch_axes:
		var axis: float = branch_axes[branch_id]
		var center_world := Vector2(cos(axis), sin(axis)) * 1500.0
		var center := _world_to_screen(center_world)
		var radius := 900.0 * _zoom
		if center.x + radius < 0.0 or center.y + radius < 0.0 or center.x - radius > size.x or center.y - radius > size.y:
			continue
		var accent: Color = BRANCH_COLORS[branch_id]
		draw_circle(center, radius, Color(accent, 0.018))


func _draw_cluster_halos() -> void:
	for cluster in _clusters:
		var center_world: Vector2 = cluster.get("center", Vector2.ZERO)
		var center := _world_to_screen(center_world)
		var radius: float = float(cluster.get("radius", 0.0)) * _zoom
		if radius < 12.0 or center.x + radius < 0.0 or center.y + radius < 0.0 or center.x - radius > size.x or center.y - radius > size.y:
			continue
		var branch := _ui_branch(str(cluster.get("branch", "")))
		var accent: Color = BRANCH_COLORS.get(branch, Color("#D8CBB0"))
		draw_circle(center, radius, Color(accent, 0.025))
		draw_arc(center, radius, 0.0, TAU, 64, Color(accent, 0.16), maxf(0.8, 1.2 * _zoom), true)
		draw_arc(center, maxf(0.0, radius - 5.0 * _zoom), 0.0, TAU, 64, Color(accent, 0.07), 1.0, true)


func _build_highlight_chain(node_id: String) -> void:
	_highlight_chain.clear()
	var pending: Array[String] = [node_id]
	while not pending.is_empty():
		var current_id: String = str(pending.pop_back())
		if _highlight_chain.has(current_id) or not _nodes_by_id.has(current_id):
			continue
		_highlight_chain[current_id] = true
		var current_node: Dictionary = _nodes_by_id[current_id]
		for prerequisite_value in current_node.get("prerequisite_ids", []):
			var prerequisite_id := str(prerequisite_value)
			if _nodes_by_id.has(prerequisite_id):
				pending.append(prerequisite_id)


func _draw_connections() -> void:
	# Draw only resolved prerequisite edges from the canonical catalogue.
	for edge in _edges:
		var source_id := str(edge.get("from", ""))
		var target_id := str(edge.get("to", ""))
		if not _positions.has(source_id) or not _positions.has(target_id):
			continue
		var source: Vector2 = _world_to_screen(_positions[source_id])
		var target: Vector2 = _world_to_screen(_positions[target_id])
		var target_node: Dictionary = _nodes_by_id.get(target_id, {})
		var edge_color: Color = BRANCH_COLORS.get(_ui_branch(str(target_node.get("branch", ""))), PATH_DIM)
		var lit := _highlight_chain.has(source_id) and _highlight_chain.has(target_id)
		var tint := edge_color if lit else edge_color.darkened(0.48)
		var alpha := 0.92 if lit else 0.28
		draw_line(source, target, Color(tint, alpha), maxf(1.0, (2.8 if lit else 1.3) * _zoom), true)

	# An unresolved Hub prerequisite is shown as a dashed inward stub only.
	# Independent roots have no upstream edge or stub.
	for node_id_value in _tbd_nodes:
		var node_id := str(node_id_value)
		if not Catalogue.is_tbd_prerequisite(node_id) or not _positions.has(node_id):
			continue
		var node_screen: Vector2 = _world_to_screen(_positions[node_id])
		var world_position: Vector2 = _positions[node_id]
		var inward := -world_position.normalized()
		var stub_end := _world_to_screen(world_position + inward * 58.0)
		_draw_dashed_line(stub_end, node_screen, Color("#D6A64E"), 3.0)


func _ui_branch(branch: String) -> String:
	return "hub" if branch == "central_hub" else branch


func _draw_dashed_line(from_point: Vector2, to_point: Vector2, color: Color, width: float) -> void:
	var delta := to_point - from_point
	var distance := delta.length()
	if distance <= 0.0:
		return
	var direction := delta / distance
	var dash_length := 7.0
	var gap_length := 5.0
	var cursor := 0.0
	while cursor < distance:
		var dash_end := minf(distance, cursor + dash_length)
		draw_line(from_point + direction * cursor, from_point + direction * dash_end, color, width, true)
		cursor += dash_length + gap_length

func _draw_nodes() -> void:
	for node in _nodes:
		var node_id := str(node.get("id", ""))
		if not _positions.has(node_id):
			continue
		var center := _world_to_screen(_positions[node_id])
		if center.x < -60 or center.y < -60 or center.x > size.x + 60 or center.y > size.y + 60:
			continue
		var radius := maxf(_node_radius(node) * _zoom, 2.5)
		var branch := _ui_branch(str(node.get("branch", "")))
		var accent: Color = BRANCH_COLORS.get(branch, Color.WHITE)
		var pending := ["proposed", "provisional"].has(str(node.get("design_status", "")))
		var fill := NODE_LOCKED if pending else NODE_FILL
		var rim := Color("#746A7D") if pending else accent
		draw_circle(center, radius + 3.0, Color("#05040A"))
		draw_circle(center, radius, fill)
		draw_arc(center, radius, 0.0, TAU, 40, rim, 2.0 if _zoom > 0.55 else 1.2, true)
		var kind := str(node.get("node_type", ""))
		var is_cluster_anchor := false
		for cluster in _clusters:
			if str(cluster.get("anchor_id", "")) == node_id:
				is_cluster_anchor = true
				break
		if kind == "Grand Keystone":
			var octagon := PackedVector2Array()
			for side in range(8):
				var angle := -PI * 0.5 + TAU * float(side) / 8.0
				octagon.append(center + Vector2(cos(angle), sin(angle)) * (radius - 2.0))
			draw_colored_polygon(octagon, Color(accent, 0.30))
			octagon.append(octagon[0])
			draw_polyline(octagon, Color("#E9D39A"), 2.0, true)
			draw_arc(center, radius + 5.0, 0.0, TAU, 48, Color(accent, 0.58), 1.6, true)
			draw_circle(center, radius * 0.34, Color(accent.lightened(0.3), 0.55))
		elif kind == "Exclusive Fork":
			draw_arc(center, radius - 4.0, 0.0, TAU, 32, accent.lightened(0.25), 2.0, true)
			draw_line(center + Vector2(-5, 0), center + Vector2(5, 0), accent, 2.0)
			draw_line(center + Vector2(0, -5), center + Vector2(0, 5), accent, 2.0)
		elif kind == "Repeatable":
			draw_arc(center, radius + 2.5, 0.0, TAU, 32, Color(accent, 0.42), 1.2, true)
			draw_string(ThemeDB.fallback_font, center + Vector2(-4, 5), "✦", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, accent)
			if node_id.ends_with("_affinity"):
				draw_arc(center, radius + 7.0, 0.0, TAU, 40, Color("#E8DCC4", 0.62), 1.2, true)
		elif is_cluster_anchor:
			draw_arc(center, radius + 5.0, 0.0, TAU, 40, Color(accent, 0.45), 1.5, true)
			draw_circle(center, radius * 0.28, Color(accent.lightened(0.3), 0.48))
		else:
			draw_circle(center, radius * 0.22, accent)
		if _highlight_chain.has(node_id):
			draw_arc(center, radius + 4.5, 0.0, TAU, 36, Color(accent.lightened(0.25), 0.72), 1.4, true)
		if node_id == _selected_id:
			draw_arc(center, radius + 9.0, 0.0, TAU, 48, Color("#FFF0BD"), 3.0, true)
		if _zoom >= 0.82:
			var font_size := 10 if _zoom < 1.05 else 12
			draw_string(ThemeDB.fallback_font, center + Vector2(radius + 5, 4), str(node.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, 190.0, font_size, Color("#D9D1E4"))


func _draw_runtime_diagnostics() -> void:
	var status := "CATALOGUE %d  |  POSITIONS %d  |  CANVAS %.0f x %.0f  |  ZOOM %.2f" % [_nodes.size(), _positions.size(), size.x, size.y, _zoom]
	draw_string(ThemeDB.fallback_font, Vector2(12.0, 22.0), status, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, Color("#F0E7D6"))
	if not _layout_errors.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(12.0, 40.0), "LAYOUT ERROR: " + str(_layout_errors[0]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 24.0, 12, Color("#FF8A72"))
	elif _nodes.size() != _positions.size():
		draw_string(ThemeDB.fallback_font, Vector2(12.0, 40.0), "NODE POSITION MISMATCH - inspect layout output", HORIZONTAL_ALIGNMENT_LEFT, size.x - 24.0, 12, Color("#FF8A72"))


func _pick_node(screen_point: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_distance := INF
	var best_depth := 2147483647
	var best_id := ""
	for node in _nodes:
		var node_id := str(node.get("id", ""))
		if not _positions.has(node_id):
			continue
		var screen_center: Vector2 = _world_to_screen(_positions[node_id])
		var distance := screen_point.distance_to(screen_center)
		var hit_radius := maxf(_node_radius(node) * clampf(_zoom, 0.58, 1.25), 28.0)
		if distance > hit_radius:
			continue
		var depth := int(_depths.get(node_id, 0))
		var is_better := distance < best_distance - 0.01
		if absf(distance - best_distance) <= 0.01:
			is_better = depth < best_depth or (depth == best_depth and (best_id.is_empty() or node_id < best_id))
		if is_better:
			best = node
			best_distance = distance
			best_depth = depth
			best_id = node_id
	return best


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at(event.position, 1.12)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at(event.position, 0.89)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
			_last_pointer = event.position
			if not event.pressed:
				var picked := _pick_node(event.position)
				if not picked.is_empty():
					_select(picked)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_offset += event.position - _last_pointer
		_last_pointer = event.position
		queue_redraw()
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = event.position
			_touch_starts[event.index] = event.position
			if _touches.size() == 2:
				var points: Array = _touches.values()
				_pinch_distance = Vector2(points[0]).distance_to(Vector2(points[1]))
				_pinch_zoom = _zoom
				_pinch_anchor = (Vector2(points[0]) + Vector2(points[1])) * 0.5
		else:
			var start: Vector2 = _touch_starts.get(event.index, event.position)
			if _touches.size() == 1 and start.distance_to(event.position) < 18.0:
				var picked := _pick_node(event.position)
				if not picked.is_empty():
					_select(picked)
			_touches.erase(event.index)
			_touch_starts.erase(event.index)
		accept_event()
	elif event is InputEventScreenDrag:
		if _touches.size() >= 2:
			_touches[event.index] = event.position
			var points: Array = _touches.values()
			var distance := Vector2(points[0]).distance_to(Vector2(points[1]))
			if _pinch_distance > 0.0:
				_zoom = clampf(_pinch_zoom * distance / _pinch_distance, MIN_ZOOM, MAX_ZOOM)
				var midpoint := (Vector2(points[0]) + Vector2(points[1])) * 0.5
				var anchor_world := _screen_to_world(_pinch_anchor)
				_offset = midpoint - anchor_world * _zoom
		else:
			_touches[event.index] = event.position
			_offset += event.relative
		queue_redraw()
		accept_event()


func _zoom_at(screen_point: Vector2, factor: float) -> void:
	var before := _screen_to_world(screen_point)
	_zoom = clampf(_zoom * factor, MIN_ZOOM, MAX_ZOOM)
	_offset = screen_point - before * _zoom
	queue_redraw()


func _select(node: Dictionary) -> void:
	_selected_id = str(node.get("id", ""))
	_build_highlight_chain(_selected_id)
	node_selected.emit(node.duplicate(true))
	queue_redraw()
