@tool
extends GraphEdit
class_name GraphManager

@export_category("References")
@export var _fsmg_editor: FSMGEditor
@export var _graph_popup_menu: PopupMenu
@export var _state_popup_menu: PopupMenu
@export var _transition_popup_menu: PopupMenu
@export var _message_popup: MessagePopup
@export var _transition_lines_container: Control
@export var _current_state_machine_label: Label
@export var _unavailable_modal: Control
@export var _pick_script_popup_menu: ScriptPicker

@onready var _base_state_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/BaseStateNode.tscn")
@onready var _base_action_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/BaseActionNode.tscn")
@onready var _ui_state_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/graph/UIStateNode.tscn")
@onready var _ui_transition_line_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/graph/UITransitionLine.tscn")

# State
var _current_state_machine: BaseStateMachine
var _selected_ui_node: StateNode
var _selected_ui_transition: TransitionLine
var _pending_ui_transition: TransitionLine

var _state_node_currently_picking: StateNode

var _base_state_to_ui_node: Dictionary[BaseState, StateNode]


func _ready() -> void:
	_update_unavailable_modal()


#TODO: MAKE "MAKE ENTRY POINT" ACTION ON POPUP MENU TO CHANGE THE STATEMACHINE'S ENTRY POINT AND SHOW IT ON STATENODE WITH A HIGHLIGH?
#region Actions


func load_state_machine(new_state_machine: BaseStateMachine) -> void:
	if not new_state_machine or not _current_state_machine_label or _current_state_machine == new_state_machine:
		return
	
	var is_new_sm: bool = _current_state_machine != new_state_machine

	# Unsubcribe from previous
	if is_new_sm and _current_state_machine:
		_current_state_machine.child_entered_tree.disconnect(_on_state_node_child_entered_tree)
		_current_state_machine.child_exiting_tree.disconnect(_on_state_node_child_exiting_tree)

	_current_state_machine = new_state_machine
	_current_state_machine_label.text = new_state_machine.name
	_update_unavailable_modal()

	# Subcribe to new
	if is_new_sm:
		_current_state_machine.child_entered_tree.connect(_on_state_node_child_entered_tree)
		_current_state_machine.child_exiting_tree.connect(_on_state_node_child_exiting_tree)
	
	# TODO: SAVE POSITIONS IN RESOURCE INSIDE STATE MACHINE?
	
	# Load all nodes
	for i: int in _current_state_machine.get_child_count():
		var child: Node = _current_state_machine.get_child(i)
		if FSMGUtils.inherits_from(child.get_script(), BaseState):
			var state: BaseState = child as BaseState
			_add_ui_state_node(state, true)


	# Connect transitions
	for origin_ui_node: StateNode in _base_state_to_ui_node.values():
		var transitions: Array[Transition] = origin_ui_node.base_state.transitions
		for trans in transitions:
			var target_node: StateNode = _base_state_to_ui_node[trans.next_state]
			_create_ui_transition_inmediate(origin_ui_node, trans.action, target_node)

	_selected_ui_node = null


# State
func _add_state(base_state_node: BaseState = null, added_via_tree: bool = false) -> void:
	# Add node to state machine if not present
	if not base_state_node:
		base_state_node = _base_state_node_prefab.instantiate()

	# Add node to graph
	_add_ui_state_node(base_state_node, added_via_tree)

	if not added_via_tree:
		_current_state_machine.add_child(base_state_node)
		if Engine.is_editor_hint() and _current_state_machine.owner:
			base_state_node.owner = _current_state_machine.owner
	

func _delete_state(ui_state_node: StateNode) -> void:
	if not ui_state_node:
		return

	var associated_base_state: BaseState = ui_state_node.base_state
	_base_state_to_ui_node.erase(associated_base_state)

	# Remove child node from state machine if present
	if associated_base_state and not associated_base_state.is_queued_for_deletion() and associated_base_state.get_parent() == _current_state_machine:
		_current_state_machine.remove_child(ui_state_node.base_state)
		print("_delete_state")

	ui_state_node.left_clicked.disconnect(_on_node_left_clicked)
	ui_state_node.delete()


# Transitions
func _start_creating_transition() -> void:
	if not _selected_ui_node:
		return

	if not _selected_ui_node.base_state or _selected_ui_node.base_state.get_script() == BaseState:
		_message_popup.show_message("Cannot add transition to unassigned state")
		return

	
	if _is_creating_transition():
		_delete_transition(_pending_ui_transition)


	_pending_ui_transition = _ui_transition_line_prefab.instantiate()
	_transition_lines_container.add_child(_pending_ui_transition)

	_pending_ui_transition.tree_exited.connect(_cleanup_transition_creation)

	_pending_ui_transition.init(_selected_ui_node, self)
	

func _finish_creating_transition(destination_node: StateNode) -> void:
	_pending_ui_transition.origin_state.add_transition(_pending_ui_transition)
	_pending_ui_transition.add_destination(destination_node)

	_pending_ui_transition.subscribe_events(_on_transition_line_left_clicked, _on_transition_line_right_clicked)
	_pending_ui_transition.trese_exited.disconnect(_cleanup_transition_creation)

	# var _base_action: BaseAction = _base_action_node_prefab.instantiate()
	# _pending_ui_transition.transition.action = _base_action
	# _current_state_machine.

	_cleanup_transition_creation()
	

func _create_ui_transition_inmediate(origin_node: StateNode, action: BaseAction, target_node: StateNode) -> void:
	var new_ui_trans: TransitionLine = _ui_transition_line_prefab.instantiate()
	_transition_lines_container.add_child(new_ui_trans)
	new_ui_trans.init(_selected_ui_node, self)
	
	origin_node.add_transition(new_ui_trans)
	new_ui_trans.add_destination(target_node)

	_pending_ui_transition.subscribe_events(_on_transition_line_left_clicked, _on_transition_line_right_clicked)


func _delete_transition(transition_line: TransitionLine) -> void:
	if not transition_line:
		return

	if transition_line.origin_state:
		transition_line.origin_state.delete_transition(transition_line)

	transition_line.queue_free()
	_cleanup_transition_creation()


#endregion


#region Graph Events


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			if event.is_pressed() and _clicked_graph_edit():
				_deselect_all()
				
	if event is InputEventKey:
		if event.is_pressed() and event.keycode == Key.KEY_DELETE:
			print("_on_gui_input")
			_delete_state(_selected_ui_node)
			
	
func _on_node_selected(state_node: StateNode) -> void:
	_deselect_all()

	_selected_ui_node = state_node
	_selected_ui_node.highlight()


func _on_node_deselected(node: Node) -> void:
	if node == _selected_ui_node:
		_deselect_current_node()


#endregion


#region Custom Events


# State Node
func _on_node_left_clicked(state_node: StateNode) -> void:
	if _is_creating_transition() and _pending_ui_transition.origin_state != state_node:
		_finish_creating_transition(state_node)


func _on_state_node_child_entered_tree(node: Node) -> void:
	var base_state_node = node as BaseState
	if not _base_state_to_ui_node.has(base_state_node):
		_add_state(base_state_node, true)


func _on_state_node_child_exiting_tree(node: Node) -> void:
	if not _base_state_to_ui_node.has(node):
		return

	var ui_node: StateNode = _base_state_to_ui_node[node as BaseState]
	
	if not ui_node:
		printerr("Unable to find node '{0}' in _base_state_to_ui_node dictionary".format([node]))
		return

	_delete_state(ui_node)


# Transitions
func _on_transition_line_left_clicked(line: TransitionLine) -> void:
	_edit_transition_line(line)


func _on_transition_line_right_clicked(line: TransitionLine) -> void:
	_edit_transition_line(line)
	var line_pos = line.get_screen_position() + get_local_mouse_position()
	show_transition_popup(line_pos)


# Script Picker
func _on_script_picker_on_script_selected(script: Script) -> void:
	if _state_node_currently_picking:
		_state_node_currently_picking.on_state_script_picked(script)
		_state_node_currently_picking = null


#endregion


#region Popup Menus


func _on_popup_request(at_position: Vector2) -> void:
	if _clicked_graph_edit():
		_graph_popup_menu.position = get_screen_position() + at_position
		_graph_popup_menu.popup()
		

func show_state_popup(position: Vector2) -> void:
	_state_popup_menu.position = position
	_state_popup_menu.popup()


func show_transition_popup(position: Vector2) -> void:
	_transition_popup_menu.position = position
	_transition_popup_menu.popup()


func _on_graph_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Add State
			_add_state()


func _on_state_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Add Transition
			_start_creating_transition()
		1: # Rename State
			if _selected_ui_node:
				_selected_ui_node.start_rename()
		2: # Delete State
			_delete_state(_selected_ui_node)


func _on_transition_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Delete Transition
			pass


#endregion


#region Helpers


func _add_ui_state_node(new_state_node: BaseState, added_via_tree: bool):
	var new_state_ui_node: StateNode = _ui_state_node_prefab.instantiate()
	new_state_ui_node.init(new_state_node)

	new_state_ui_node.left_clicked.connect(_on_node_left_clicked)
	new_state_ui_node.pick_state_requested.connect(_display_pick_script_popup_menu)

	_base_state_to_ui_node[new_state_node] = new_state_ui_node
	add_child(new_state_ui_node)

	if added_via_tree: # TODO: THIS SHOULD BE POSITIONED BETTER
		new_state_ui_node.position_offset = scroll_offset / zoom
	else:
		var local_mouse_pos = get_global_mouse_position() - global_position
		new_state_ui_node.position_offset = (local_mouse_pos + scroll_offset) / zoom


func _deselect_all() -> void:
	_pick_script_popup_menu.hide()
	_deselect_current_node()
	_deselect_current_transition()


func _deselect_current_node() -> void:
	if _selected_ui_node:
		_selected_ui_node.unhighlight()
		_selected_ui_node = null


func _deselect_current_transition() -> void:
	if _selected_ui_transition:
		_fsmg_editor.edit(null)
		_selected_ui_transition.unhighlight()
		_selected_ui_transition = null

	
func _clicked_graph_edit() -> bool:
	return get_viewport().gui_get_hovered_control() is GraphManager


func _cleanup_transition_creation() -> void:
	_pending_ui_transition = null


func _is_creating_transition() -> bool:
	return _pending_ui_transition != null


func _update_unavailable_modal() -> void:
	_unavailable_modal.visible = _current_state_machine == null


func _display_pick_script_popup_menu(node: StateNode) -> void:
	_state_node_currently_picking = node
	_pick_script_popup_menu.display(ScriptPicker.FSMScriptType.STATE)


func _edit_transition_line(line: TransitionLine) -> void:
	_fsmg_editor.edit(line)
	_deselect_all()
	_selected_ui_transition = line

#endregion
