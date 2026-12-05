@tool
extends Control
class_name TransitionLine

@export_category("Settings")
@export var line_color: Color = Color.AQUAMARINE
@export var line_width: float = 2.0


signal linked_transition


# State
var _origin_state: StateNode
var _destination_state: StateNode
var _is_configured: bool
var _current_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	_current_pos = get_local_mouse_position()
	queue_redraw()


func init(center_control: Control) -> void:
	_origin_state = center_control


func set_destination(state_node: StateNode) -> void:
	_destination_state = state_node
	_current_pos = _get_state_node_center(state_node)
	queue_redraw()
	_is_configured = true


func _process(delta: float) -> void:
	if _is_configured:
		return

	var new_mouse_pos: Vector2 = get_local_mouse_position()
	if new_mouse_pos != _current_pos:
			_current_pos = new_mouse_pos
			queue_redraw()


func _draw() -> void:
	draw_line(_get_state_node_center(_origin_state), _current_pos, line_color, line_width, true)


func _unhandled_input(event: InputEvent) -> void:
	if _is_configured:
		return

	if event.is_pressed() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		queue_free()

	
func _get_state_node_center(control: Control) -> Vector2:
	var control_global: Vector2 = control.get_global_rect().get_center()
	return get_global_transform().affine_inverse() * control_global