extends Control
class_name MetaUpgradeTreeCanvas

signal node_selected(node: Dictionary)

const HUB_CENTER := Vector2.ZERO
const BRANCH_ANGLES := {
	"tides": -PI * 0.5,
	"tempest": 0.0,
	"ember": PI * 0.5,
	"verdant": PI
}
const BRANCH_COLORS := {
	"hub": Color("#C9A7FF"),
	"tides": Color("#55BDEB"),
	"tempest": Color("#8FD58B"),
	"ember": Color("#F08A62"),
	"verdant": Color("#B6D879")
}
const BACKGROUND := Color("#090711")
const PATH_DIM := Color("#51485F")
const NODE_FILL := Color("#171321")
const NODE_LOCKED := Color("#211D2A")

var _nodes: Array[Dictionary] = []
var _nodes_by_id: Dictionary = {}
var _positions: Dictionary = {}
var _selected_id := ""
var _zoom := 0.72
var _offset := Vector2.ZERO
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


func set_catalogue(nodes: Array[Dictionary]) -> void:
	_nodes = nodes
	_nodes_by_id.clear()
	for node in _nodes:
		_nodes_by_id[str(node.get("id", ""))] = node
	_build_positions()
	_offset = size * 0.5
	queue_redraw()


func focus_node(node_id: String) -> void:
	if not _positions.has(node_id):
		return
	_offset = size * 0.5 - Vector2(_positions[node_id]) * _zoom
	queue_redraw()


func set_selected_node(node_id: String) -> void:
	_selected_id = node_id
	queue_redraw()


func _build_positions() -> void:
	_positions.clear()
	var hub_nodes: Array[Dictionary] = []
	var branch_nodes := {"tides": [], "tempest": [], "ember": [], "verdant": []}
	for node in _nodes:
		var branch := str(node.get("branch", ""))
		if branch == "central_hub":
			hub_nodes.append(node)
		elif branch_nodes.has(branch):
			branch_nodes[branch].append(node)

	# Central Hub forms a dense inner constellation around a central anchor.
	for i in range(hub_nodes.size()):
		var angle := -PI * 0.5 + TAU * float(i) / maxf(1.0, float(hub_nodes.size()))
		var radius := 145.0 + float(i % 3) * 34.0
		_positions[str(hub_nodes[i]["id"])] = Vector2(cos(angle), sin(angle)) * radius

	# Each outer branch grows in its own direction. Prerequisite edges are drawn
	# from the catalogue, so the visible paths remain tied to the approved graph.
	for branch_id in branch_nodes:
		var list: Array = branch_nodes[branch_id]
		var base_angle: float = BRANCH_ANGLES[branch_id]
		var ring_size := 8
		for i in range(list.size()):
			var ring := int(i / ring_size)
			var slot := i % ring_size
			var count_in_ring := mini(ring_size, list.size() - ring * ring_size)
			var spread := (float(slot) - float(count_in_ring - 1) * 0.5) * 0.105
			var angle := base_angle + spread
			var radius := 330.0 + float(ring) * 205.0
			_positions[str(list[i]["id"])] = Vector2(cos(angle), sin(angle)) * radius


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
	_draw_connections()
	_draw_nodes()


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


func _draw_connections() -> void:
	var center := _world_to_screen(HUB_CENTER)
	for branch_id in BRANCH_ANGLES:
		var angle: float = BRANCH_ANGLES[branch_id]
		var color: Color = BRANCH_COLORS[branch_id]
		var endpoint := Vector2(cos(angle), sin(angle)) * 270.0
		draw_line(center, _world_to_screen(endpoint), color.darkened(0.48), 4.0 * _zoom)

	for node in _nodes:
		var node_id := str(node.get("id", ""))
		if not _positions.has(node_id):
			continue
		var target: Vector2 = _world_to_screen(_positions[node_id])
		var prerequisites: Array = node.get("prerequisite_ids", [])
		var drew_edge := false
		for prerequisite_id in prerequisites:
			if _positions.has(str(prerequisite_id)):
				var source: Vector2 = _world_to_screen(_positions[str(prerequisite_id)])
				var edge_color: Color = BRANCH_COLORS.get(_ui_branch(str(node.get("branch", ""))), PATH_DIM)
				draw_line(source, target, edge_color.darkened(0.28), maxf(1.0, 2.0 * _zoom), true)
				drew_edge = true
		if not drew_edge:
			var branch := str(node.get("branch", ""))
			var anchor := center
			if branch != "central_hub":
				var angle: float = BRANCH_ANGLES.get(branch, 0.0)
				anchor = _world_to_screen(Vector2(cos(angle), sin(angle)) * 270.0)
			draw_line(anchor, target, BRANCH_COLORS.get(_ui_branch(branch), PATH_DIM).darkened(0.35), maxf(1.0, 2.0 * _zoom), true)


func _ui_branch(branch: String) -> String:
	return "hub" if branch == "central_hub" else branch


func _draw_nodes() -> void:
	for node in _nodes:
		var node_id := str(node.get("id", ""))
		if not _positions.has(node_id):
			continue
		var center := _world_to_screen(_positions[node_id])
		if center.x < -60 or center.y < -60 or center.x > size.x + 60 or center.y > size.y + 60:
			continue
		var radius := _node_radius(node) * clampf(_zoom, 0.58, 1.25)
		var branch := _ui_branch(str(node.get("branch", "")))
		var accent: Color = BRANCH_COLORS.get(branch, Color.WHITE)
		var pending := ["proposed", "provisional"].has(str(node.get("design_status", "")))
		var fill := NODE_LOCKED if pending else NODE_FILL
		var rim := Color("#746A7D") if pending else accent
		draw_circle(center, radius + 3.0, Color("#05040A"))
		draw_circle(center, radius, fill)
		draw_arc(center, radius, 0.0, TAU, 40, rim, 2.0 if _zoom > 0.55 else 1.2, true)
		var kind := str(node.get("node_type", ""))
		if kind == "Grand Keystone":
			var diamond := PackedVector2Array([
				center + Vector2(0, -radius + 4), center + Vector2(radius - 4, 0),
				center + Vector2(0, radius - 4), center + Vector2(-radius + 4, 0)
			])
			draw_colored_polygon(diamond, accent.darkened(0.18))
			draw_arc(center, radius + 5.0, 0.0, TAU, 40, Color("#E9D39A"), 2.0, true)
		elif kind == "Exclusive Fork":
			draw_arc(center, radius - 4.0, 0.0, TAU, 32, accent.lightened(0.25), 2.0, true)
			draw_line(center + Vector2(-5, 0), center + Vector2(5, 0), accent, 2.0)
			draw_line(center + Vector2(0, -5), center + Vector2(0, 5), accent, 2.0)
		else:
			var glyph := "✦" if kind == "Repeatable" else "•"
			draw_string(ThemeDB.fallback_font, center + Vector2(-4, 5), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, accent)
		if node_id == _selected_id:
			draw_arc(center, radius + 9.0, 0.0, TAU, 48, Color("#FFF0BD"), 3.0, true)
		if _zoom >= 0.82:
			var font_size := 10 if _zoom < 1.05 else 12
			draw_string(ThemeDB.fallback_font, center + Vector2(radius + 5, 4), str(node.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, 190.0, font_size, Color("#D9D1E4"))


func _pick_node(screen_point: Vector2) -> Dictionary:
	var world := _screen_to_world(screen_point)
	var best: Dictionary = {}
	var best_distance := INF
	for node in _nodes:
		var node_id := str(node.get("id", ""))
		if not _positions.has(node_id):
			continue
		var distance: float = world.distance_to(_positions[node_id])
		var hit_radius := _node_radius(node) + 12.0 / _zoom
		if distance <= hit_radius and distance < best_distance:
			best = node
			best_distance = distance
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
				_zoom = clampf(_pinch_zoom * distance / _pinch_distance, 0.42, 1.8)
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
	_zoom = clampf(_zoom * factor, 0.42, 1.8)
	_offset = screen_point - before * _zoom
	queue_redraw()


func _select(node: Dictionary) -> void:
	_selected_id = str(node.get("id", ""))
	node_selected.emit(node.duplicate(true))
	queue_redraw()
