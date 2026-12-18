@tool
extends PanelContainer
class_name FSMGEditor


@export_category("References")
@export var _pick_script_popup_menu: ScriptPicker
@export var _display_name_line_edit: LineEdit
@export var _pick_action_script_btn: Button
@export var _condition_checkbox: CheckBox
@export var _pick_next_state_script_btn: Button

const BASE_STATE_SCRIPT: Script = preload("res://addons/FSMG/assets/scripts/state_machine/base_state.gd")
const BASE_ACTION_SCRIPT: Script = preload("res://addons/FSMG/assets/scripts/state_machine/base_action.gd")

# State
var _current_transition_line: TransitionLine

var _dragging := false
var _drag_offset := Vector2.ZERO


func _ready() -> void:
	hide()
	
# TODO: MAKE GENERIC SCRIPT PICKER BUTTON NODE
# TODO: MAKE SCRIPT PICKER WORK HERE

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

	if trans.action:
		_pick_action_script_btn.text = trans.action.get_script().resource_path.get_file()

	if trans.condition:
		_condition_checkbox.button_pressed = trans.condition

	if trans.next_state:
		_pick_next_state_script_btn.text = trans.next_state.get_script().resource_path.get_file()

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


func _on_pick_action_button_pressed() -> void:
	_pick_script_popup_menu.display(ScriptPicker.FSMScriptType.ACTION)


func _on_pick_next_state_button_pressed() -> void:
	_pick_script_popup_menu.display(ScriptPicker.FSMScriptType.STATE)


func _on_display_name_line_edit_text_changed(new_text: String) -> void:
	if not _current_transition_line or not _current_transition_line.transition:
		return
	
	_current_transition_line.update_transition_label_text(new_text)


func _on_action_script_picked(action: Script) -> void:
	_set_button_label(_pick_action_script_btn, action)
	_current_transition_line.transition.action = action


func _on_condition_check_box_toggled(toggled_on: bool) -> void:
	if not _current_transition_line or not _current_transition_line.transition:
		return

	_current_transition_line.transition.condition = toggled_on
	_current_transition_line.update_transition_label()


func _on_next_state_script_picked(next_state: Script) -> void:
	_set_button_label(_pick_next_state_script_btn, next_state)


func _on_script_picker_on_script_selected(script: Script) -> void:
	if _script_inherits_from(script, BASE_ACTION_SCRIPT):
		_on_action_script_picked(script)
	elif _script_inherits_from(script, BASE_STATE_SCRIPT):
		_on_next_state_script_picked(script)

#region Helpers


func _script_inherits_from(script: Script, base_script: Script) -> bool:
	if not script or not base_script:
		return false

	var current: Script = script
	while current != null:
		if current == base_script:
			return true
		current = current.get_base_script()

	return false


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


func _set_button_label(button: Button, script: Script) -> void:
	var file_string: String = script.resource_path.get_file()
	button.text = file_string


#endregion
