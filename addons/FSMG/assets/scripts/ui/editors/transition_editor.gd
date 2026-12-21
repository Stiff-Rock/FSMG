@tool
extends Control
class_name TransitionEditor

@export_category("References")
@export var _fsmg_editor: FSMGEditor
@export var _display_name_line_edit: LineEdit
@export var _pick_action_script_btn: Button
@export var _condition_checkbox: CheckBox
@export var _pick_next_state_script_btn: Button
@export var _fields_vbox: VBoxContainer
@export var _empty_indicator_label: Label

# Signals
signal action_added()
signal action_deleted()


# State
var _current_transition_line: UITransitionLine


func edit(transition_line: UITransitionLine) -> void:
	_current_transition_line = transition_line

	_display_name_line_edit.text = transition_line.display_name

	var trans: Transition = transition_line.transition
	if trans:
		_update_fields(trans)
	
	_update_empty_indicator()
	show()


#region Custom Events


func _on_pick_action_button_pressed() -> void:
	_fsmg_editor.open_fsmg_pick_popup_menu(FSMGUtils.FSMGPickType.ACTION_NODE, _on_action_script_picked)


# TODO: THIS SHOULD NOT BE A SCRIPT PICKER, IT SHOULD BE A NODE PICKER
func _on_pick_next_state_button_pressed() -> void:
	_fsmg_editor.open_fsmg_pick_popup_menu(FSMGUtils.FSMGPickType.STATE_NODE, _on_next_state_node_picked)


func _on_display_name_line_edit_text_changed(new_text: String) -> void:
	if not _current_transition_line or not _current_transition_line.transition:
		return
	
	_current_transition_line.update_transition_name(new_text)


func _on_action_script_picked(action: Script) -> void:
	_set_button_label(_pick_action_script_btn, action)
	# TODO: _current_transition_line.transition.action = action


func _on_condition_check_box_toggled(toggled_on: bool) -> void:
	if not _current_transition_line or not _current_transition_line.transition:
		return

	_current_transition_line.transition.condition = toggled_on
	_current_transition_line.update_transition_label()


func _on_next_state_node_picked(next_state: BaseState) -> void:
	_set_button_label(_pick_next_state_script_btn, next_state.get_script())


#endregion


#region Helpers


func _update_fields(trans: Transition) -> void:
	if trans.action:
		_set_button_label(_pick_action_script_btn, trans.action.get_script())

	if trans.condition:
		_condition_checkbox.button_pressed = trans.condition

	if trans.next_state:
		_set_button_label(_pick_next_state_script_btn, trans.next_state.get_script())


func _clear_fields(trans: Transition) -> void:
		_display_name_line_edit.text = ""
		_pick_action_script_btn.text = "Pick Action"
		_condition_checkbox.button_pressed = false
		_pick_next_state_script_btn.text = "Pick Next State"


func _set_button_label(button: Button, script: Script) -> void:
	var file_string: String = script.resource_path.get_file()
	button.text = file_string


func _update_empty_indicator() -> void:
	var selected: bool = _current_transition_line != null
	print("selected: ", selected)
	_fields_vbox.visible = selected
	_empty_indicator_label.visible = !selected


#endregion


func _enter_tree() -> void:
	if _fsmg_editor or not _fsmg_editor.fsmg_manager:
		return

	if not _fsmg_editor.fsmg_manager.current_state_machine_changed.is_connected(_clear_fields):
		_fsmg_editor.fsmg_manager.current_state_machine_changed.connect(_clear_fields)


func _exit_tree() -> void:
	if _fsmg_editor or not _fsmg_editor.fsmg_manager:
		return

	if _fsmg_editor.fsmg_manager.current_state_machine_changed.is_connected(_clear_fields):
		_fsmg_editor.fsmg_manager.current_state_machine_changed.disconnect(_clear_fields)
