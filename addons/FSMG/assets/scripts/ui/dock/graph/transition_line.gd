@tool
extends Control
class_name UITransitionLine

@export_category("Settings")
@export var _line_color: Color = Color.AQUAMARINE
@export var _line_highlight_color: Color = Color.YELLOW
@export_range(1.0, 10.0) var _line_width: float = 2.0

@export_range(5.0, 50.0) var _arrow_width: float = 5.0
@export_range(5.0, 50.0) var _arrow_lenght: float = 5.0

@export_range(0.0, 25.0, 0.5) var _label_y_offset: float = 10.0

@export_category("Own References")
@export var _label: Label
var _graph: GraphManager


signal left_clicked(transition_line: UITransitionLine)
signal right_clicked(transition_line: UITransitionLine)


# State
var _is_configured: bool
var _current_color: Color

var transition: Transition
var origin_state: UIStateNode
var _destination_state: UIStateNode

var display_name: String = "NewTransition"

var _arrow_polys: Array[PackedVector2Array] = []
var _origin_pos: Vector2 = Vector2.ZERO
var _destination_pos: Vector2 = Vector2.ZERO

# TODO: IF STATE HAVE MULTIPLE TRANSITIONS TO THE SAME, IT OVERLAPS

# Set-Up
func _ready() -> void:
	transition = Transition.new()
	_current_color = _line_color
	_label.reset_size()
	_destination_pos = get_local_mouse_position()
	queue_redraw()


func _process(delta: float) -> void:
	if _is_configured:
		return

	var new_mouse_pos: Vector2 = get_local_mouse_position()
	if new_mouse_pos != _destination_pos:
			_destination_pos = new_mouse_pos
			queue_redraw()


func _draw() -> void:
	if origin_state:
		_origin_pos = _get_state_node_center(origin_state)
	
	if _destination_state:
		_destination_pos = _get_state_node_center(_destination_state)

	# Main line
	draw_line(_origin_pos, _destination_pos, _current_color, _line_width, true)

	var dir: Vector2 = _origin_pos.direction_to(_destination_pos)
	var center = (_origin_pos + _destination_pos) / 2
	
	_center_label(dir, center)

	_arrow_polys.clear()
	_draw_arrow(dir, center)
	_draw_arrow(dir, _destination_pos)


func _unhandled_input(event: InputEvent) -> void:
	if _is_configured:
		return

	if event.is_pressed() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		queue_free()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			_on_left_clicked()
		elif event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			_on_right_clicked()

	if event is InputEventKey and event.is_pressed():
		if event.key_code == Key.KEY_F2:
			pass # TODO: MAKE RENAME DISPLAYNAME


func _has_point(point: Vector2) -> bool:
	if not _is_configured:
		return false


	for poly in _arrow_polys:
		if Geometry2D.is_point_in_polygon(point, poly):
			return true

	if _origin_pos.distance_to(_destination_pos) > 0.0:
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(point, _origin_pos, _destination_pos)

		var _hit_margin: float = 10.0
		var max_dist: float = maxf(_line_width / 2, _hit_margin)
		if point.distance_to(closest) <= max_dist:
			return true

	return false


func _exit_tree() -> void:
	if is_instance_valid(origin_state):
		_disconnect_node_redraw_signals(origin_state)

	if is_instance_valid(_destination_state):
		_disconnect_node_redraw_signals(_destination_state)

	if _graph and _graph.scroll_offset_changed.is_connected(queue_redraw):
		_graph.scroll_offset_changed.disconnect(queue_redraw)


# Actions
func init(node: UIStateNode, graph: GraphManager) -> void:
	origin_state = node
	_connect_node_redraw_signals(node)

	_graph = graph
	_graph.scroll_offset_changed.connect(_redraw)


func add_destination(state_node: UIStateNode) -> void:
	_destination_state = state_node
	_connect_node_redraw_signals(state_node)
	_destination_pos = _get_state_node_center(state_node)
	queue_redraw()
	_is_configured = true
	transition.next_state = state_node.base_state


func _on_left_clicked() -> void:
	left_clicked.emit(self)
	_highlight()


func _on_right_clicked() -> void:
	right_clicked.emit(self)
	_highlight()


func _highlight() -> void:
	_current_color = _line_highlight_color
	queue_redraw()


func unhighlight() -> void:
	_current_color = _line_color
	queue_redraw()


#region Helpers


func _center_label(dir: Vector2, center: Vector2) -> void:
	if not _label or dir == Vector2.ZERO:
		return

	# Rotation
	var angle: float = dir.angle()
	if abs(angle_difference(0.0, angle)) > PI / 2:
		angle += PI
	_label.rotation = angle

	var normal: Vector2 = dir.orthogonal()
	if normal.y > 0.0:
		normal = - normal

	var half_size: Vector2 = _label.size / 2
	var offset_dist: float = half_size.y + _label_y_offset
	var target_center_global: Vector2 = get_global_transform() * (center + normal * offset_dist)
	var rotated_half_size: Vector2 = half_size.rotated(angle)

	_label.global_position = target_center_global - rotated_half_size
	

func _draw_arrow(dir: Vector2, target: Vector2) -> void:
	var _antialias_outline_width = 1.0
	var perpendicular: Vector2 = dir.orthogonal()

	var tip: Vector2 = target + dir * _arrow_lenght
	var base: Vector2 = target - dir * _arrow_lenght

	var final_arrow_width = _arrow_width - _antialias_outline_width
	var left: Vector2 = base + perpendicular * final_arrow_width
	var right: Vector2 = base - perpendicular * final_arrow_width
	
	draw_colored_polygon(PackedVector2Array([tip, left, right]), _current_color)

	var closed_points := PackedVector2Array([tip, left, right, tip])
	_arrow_polys.append(closed_points)
	draw_polyline(closed_points, _current_color, _antialias_outline_width, true)

	
func _get_state_node_center(control: Control) -> Vector2:
	var control_global_pos: Vector2 = control.get_global_rect().get_center()
	return get_global_transform().affine_inverse() * control_global_pos


func _connect_node_redraw_signals(state_node: UIStateNode) -> void:
	if not state_node:
		return

	if not state_node.resize_request.is_connected(_redraw):
		state_node.resize_request.connect(_redraw)

	if not state_node.position_offset_changed.is_connected(_redraw):
		state_node.position_offset_changed.connect(_redraw)


func _disconnect_node_redraw_signals(state_node: UIStateNode) -> void:
	if not state_node:
		return

	if state_node.resize_request.is_connected(_redraw):
		state_node.resize_request.disconnect(_redraw)

	if state_node.position_offset_changed.is_connected(_redraw):
		state_node.position_offset_changed.disconnect(_redraw)


func _redraw(x = null) -> void:
	queue_redraw()


func update_transition_label() -> void:
	update_transition_name(display_name)


func update_transition_name(text: String) -> void:
	_label.text = text + " == {0}".format([transition.condition])
	_label.reset_size()
	transition.name = text
	queue_redraw()


func subscribe_events(left_click_callback: Callable, right_click_callback: Callable) -> void:
	left_clicked.connect(left_click_callback)
	right_clicked.connect(right_click_callback)


#endregion
