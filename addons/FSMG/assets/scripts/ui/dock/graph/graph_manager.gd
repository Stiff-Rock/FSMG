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
@export var _pick_script_popup_menu: FSMGPicker

@onready var _ui_state_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/graph/UIStateNode.tscn")
@onready var _ui_transition_line_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/graph/UITransitionLine.tscn")


# Signals
signal state_ui_added(ui_state_node: UIStateNode)
signal state_ui_deleted(ui_state_node: UIStateNode)

# TODO:
signal action_ui_added()
signal action_ui_deleted()

signal transition_line_added(ui_transition_line: UITransitionLine)
signal transition_line_deleted(ui_transition_line: UITransitionLine)


# TODO: MEGA TODO SUPER IMPORTANT!!!
# TODO:
# TODO:
# TODO: MAKE IN THE FSMG A TAB THAT HAS A LIST OF ADDED ACTIONS, AND WHEN EDITING A TRANSITION, 
# PICK A ACTION INSTANCE INSTEAD OF A SCRIPT,
#
# ALSO, PORT EVERYTHING REALTED TO ACUTALLY EDITING THE STATEMACHINE NODE, DO ON FSMGManager INSTEAD OF HERE
# AND ONLY DO GRPAH RELATED STUFF HERE

# State
var _selected_ui_node: UIStateNode
var _selected_ui_transition: UITransitionLine
var _pending_ui_transition: UITransitionLine

var _state_node_currently_picking: UIStateNode


#TODO: MAKE "MAKE ENTRY POINT" ACTION ON POPUP MENU TO CHANGE THE STATEMACHINE'S ENTRY POINT AND SHOW IT ON STATENODE WITH A HIGHLIGH?
#region Actions


func load_state_machine(new_state_machine: BaseStateMachine) -> void:
	_current_state_machine_label.text = new_state_machine.name

	# TODO: LOAD GRAPH FROM STATEMACHINE AND DELTE PREVIOUS IF ANY
	# # Load all nodes
	# for i: int in current_state_machine.get_child_count():
	# 	var child: Node = current_state_machine.get_child(i)
	# 	if FSMGUtils.inherits_from(child.get_script(), BaseState):
	# 		var state: BaseState = child as BaseState
	# 		_add_ui_state_node(state, true)


	# # Connect transitions
	# for origin_ui_node: UIStateNode in _base_state_to_ui_node.values():
	# 	var transitions: Array[Transition] = origin_ui_node.base_state.transitions
	# 	for trans in transitions:
	# 		var target_node: UIStateNode = _base_state_to_ui_node[trans.next_state]
	# 		_add_transition_inmediate(origin_ui_node, trans.action, target_node)

	_selected_ui_node = null


# State
func _add_ui_state() -> void:
	var new_state_ui_node: UIStateNode = _ui_state_node_prefab.instantiate()
	new_state_ui_node.left_clicked.connect(_on_node_left_clicked)
	new_state_ui_node.pick_state_requested.connect(_display_fmsg_pick_popup_menu)
	add_child(new_state_ui_node)

	var local_mouse_pos = get_global_mouse_position() - global_position
	new_state_ui_node.position_offset = (local_mouse_pos + scroll_offset) / zoom

	state_ui_added.emit(new_state_ui_node)
	

func _delete_ui_state(ui_state_node: UIStateNode) -> void:
	if not ui_state_node:
		return

	ui_state_node.left_clicked.disconnect(_on_node_left_clicked)
	ui_state_node.queue_free()

	state_ui_added.emit(ui_state_node)


# Transitions
func _start_creating_transition() -> void:
	if not _selected_ui_node:
		_message_popup.show_message("No state selected to start creating transition")
		return

	if not _selected_ui_node.base_state or _selected_ui_node.base_state.get_script() == BaseState:
		_message_popup.show_message("Cannot add transition to unassigned state")
		return

	if _is_creating_transition():
		_delete_transition(_pending_ui_transition)

	_pending_ui_transition = _ui_transition_line_prefab.instantiate()
	_transition_lines_container.add_child(_pending_ui_transition)

	_pending_ui_transition.tree_exited.connect(_cancel_transition_creation)

	_pending_ui_transition.init(_selected_ui_node, self)
	

func _add_transition(destination_node: UIStateNode) -> void:
	_pending_ui_transition.add_destination(destination_node)

	_pending_ui_transition.subscribe_events(_on_transition_line_left_clicked, _on_transition_line_right_clicked)
	_pending_ui_transition.tree_exited.disconnect(_cancel_transition_creation)

	transition_line_added.emit(_pending_ui_transition)
	_pending_ui_transition = null

	# var _base_action: BaseAction = _base_action_node_prefab.instantiate()
	# _pending_ui_transition.transition.action = _base_action
	# current_state_machine.

	
# func _add_transition_inmediate(origin_node: UIStateNode, action: BaseAction, target_node: UIStateNode) -> void:
# 	var new_ui_trans: UITransitionLine = _ui_transition_line_prefab.instantiate()
# 	_transition_lines_container.add_child(new_ui_trans)
# 	new_ui_trans.init(_selected_ui_node, self)
	
# 	origin_node.add_transition(new_ui_trans)
# 	new_ui_trans.add_destination(target_node)

# 	_pending_ui_transition.subscribe_events(_on_transition_line_left_clicked, _on_transition_line_right_clicked)


func _delete_transition(transition_line: UITransitionLine) -> void:
	if not transition_line:
		return

	if transition_line.origin_state:
		transition_line.origin_state.delete_transition(transition_line)

	transition_line.queue_free()
	transition_line_deleted.emit(transition_line)


#endregion


#region Graph Events


func _on_gui_input(event: InputEvent) -> void:
	if FSMGUtils.is_left_click(event) and _clicked_graph_edit():
		_deselect_all()
				
	if FSMGUtils.is_key_press(event, Key.KEY_DELETE):
		print("DELETE ONN GRAPH MANAGER PRESSED")
		_delete_ui_state(_selected_ui_node)
			
	
func _on_node_selected(state_node: UIStateNode) -> void:
	_deselect_all()

	_selected_ui_node = state_node
	_selected_ui_node.highlight()


func _on_node_deselected(node: Node) -> void:
	if node == _selected_ui_node:
		_deselect_current_node()


#endregion


#region Custom Events


# State Node
func _on_node_left_clicked(state_node: UIStateNode) -> void:
	if _is_creating_transition() and _pending_ui_transition.origin_state != state_node:
		_add_transition(state_node)


# Transitions
func _on_transition_line_left_clicked(line: UITransitionLine) -> void:
	_edit_transition_line(line)


func _on_transition_line_right_clicked(line: UITransitionLine) -> void:
	_edit_transition_line(line)
	var line_pos = line.get_screen_position() + get_local_mouse_position()
	show_transition_popup(line_pos)


# Script Picker
func _on_script_picker_script_selected(script: Script) -> void:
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
			_add_ui_state()


func _on_state_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Add Transition
			_start_creating_transition()
		1: # Rename State
			if _selected_ui_node:
				_selected_ui_node.start_rename()
		2: # Delete State
			_delete_ui_state(_selected_ui_node)


func _on_transition_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Delete Transition
			pass


#endregion


#region Helpers


func _deselect_all() -> void:
	_pick_script_popup_menu.close()
	_deselect_current_node()
	_deselect_current_transition()


func _deselect_current_node() -> void:
	if _selected_ui_node:
		_selected_ui_node.unhighlight()
		_selected_ui_node = null


func _deselect_current_transition() -> void:
	if _selected_ui_transition:
		_fsmg_editor.edit_transitionn(null)
		_selected_ui_transition.unhighlight()
		_selected_ui_transition = null

	
func _clicked_graph_edit() -> bool:
	return get_viewport().gui_get_hovered_control() is GraphManager


func _cancel_transition_creation() -> void:
	if _pending_ui_transition and not _pending_ui_transition.is_queued_for_deletion():
		_pending_ui_transition.queue_free()

	_pending_ui_transition = null


func _is_creating_transition() -> bool:
	return _pending_ui_transition != null


func _display_fmsg_pick_popup_menu(node: UIStateNode) -> void:
	_state_node_currently_picking = node
	_pick_script_popup_menu.display(FSMGUtils.FSMGPickType.STATE_SCRIPT, _on_script_picker_script_selected)


func _edit_transition_line(line: UITransitionLine) -> void:
	_fsmg_editor.edit_transitionn(line)
	_deselect_all()
	_selected_ui_transition = line


#endregion
