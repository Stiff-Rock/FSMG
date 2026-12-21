@tool
extends Control
class_name FSMGManager

@export_category("References")
@export var _graph: GraphManager
@export var _fsmg_editor: FSMGEditor
@export var _unavailable_modal: Control

signal current_state_machine_changed(new_state_machine: BaseStateMachine)


# State
var _base_state_to_ui_node: Dictionary[BaseState, UIStateNode]


func _ready() -> void:
	_unavailable_modal.visible = true


func load_state_machine(new_state_machine: BaseStateMachine):
	if not new_state_machine or _get_state_machine() == new_state_machine:
		return

	FSMGUtils.current_state_machine = new_state_machine
	_graph.load_state_machine(new_state_machine)
	_update_unavailable_modal()
	current_state_machine_changed.emit()


#region External Events


func _on_graph_edit_state_ui_added(ui_state_node: UIStateNode) -> void:
	var new_state: BaseState = BaseState.new()

	ui_state_node.init(new_state)
	_base_state_to_ui_node[new_state] = ui_state_node

	FSMGUtils.add_child_to_tree(_get_state_machine(), new_state, true)


func _on_graph_edit_state_ui_deleted(ui_state_node: UIStateNode) -> void:
	var state: BaseState = ui_state_node.base_state
	_base_state_to_ui_node.erase(state)

	if state and not state.is_queued_for_deletion() and state.get_parent() == _get_state_machine():
		_get_state_machine().remove_child(state)

# NOTE: Action node creation is in action_editor.gd

func _on_graph_edit_transition_line_added(ui_transition_line: UITransitionLine) -> void:
	var state: BaseState = ui_transition_line.origin_state.base_state
	FSMGUtils.add_child_to_tree(state, ui_transition_line.transition)


func _on_graph_edit_transition_line_deleted(ui_transition_line: UITransitionLine) -> void:
	var state: BaseState = ui_transition_line.origin_state.base_state
	state.remove_child(ui_transition_line.transition)


#endregion


#region Helpers


func _get_state_machine() -> BaseStateMachine:
	return FSMGUtils.current_state_machine


func _update_unavailable_modal() -> void:
	_unavailable_modal.visible = _get_state_machine() == null


#endregion