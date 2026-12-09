@tool
extends PanelContainer
class_name FSMGEditor


@export_category("References")
@export var _display_name_line_edit: LineEdit
@export var _action_btn: Button
@export var _condition_checkbox: CheckBox
@export var _next_state_btn: Button

# State
var _current_transition_line: TransitionLine

var _dragging := false
var _drag_offset := Vector2.ZERO


func _ready() -> void:
	hide()


func edit(transition_line: TransitionLine) -> void:
	if not transition_line or not transition_line.transition:
		hide()
		_current_transition_line = null
		return

	_current_transition_line = transition_line

	_display_name_line_edit.text = transition_line.display_name

	var trans: Transition = transition_line.transition

	if not trans:
		return

	# if trans.action:
	# 	_action_resource_picker.edited_resource = trans.action

	if trans.condition:
		_condition_checkbox.button_pressed = trans.condition

	# if trans.next_state:
	# 	_next_resource_picker.edited_resource = trans.next_state

	_clamp_position(position)
	show()
	
	
func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_drag_offset = get_local_mouse_position()
			accept_event()
		elif _dragging:
			_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_clamp_position(get_global_mouse_position())


func _clamp_position(new_pos: Vector2) -> void:
	var target_pos: Vector2 = position + (new_pos - (global_position + _drag_offset))
	var parent_size: Vector2 = get_parent_area_size()

	var max_x: float = maxf(0.0, parent_size.x - size.x)
	var max_y: float = maxf(0.0, parent_size.y - size.y)

	position = Vector2(
		clampf(target_pos.x, 0.0, max_x),
		clampf(target_pos.y, 0.0, max_y)
	)

	accept_event()


func _on_display_name_line_edit_text_changed(new_text: String) -> void:
	if not _current_transition_line or not _current_transition_line.transition:
		return
	
	_current_transition_line.update_transition_label_text(new_text)


func _on_action_button_pressed() -> void:
	print("CHANGED ACTION")


func _on_condition_check_box_toggled(toggled_on: bool) -> void:
	if not _current_transition_line or not _current_transition_line.transition:
		return

	_current_transition_line.transition.condition = toggled_on
	_current_transition_line.update_transition_label()
	print("CHANGED CONDITION: ", toggled_on)


func _on_next_state_button_pressed() -> void:
	print("CHANGED NEXT STATE")
