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
@onready var _ui_state_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/graph/UIStateNode.tscn")
@onready var _ui_transition_line_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/graph/UITransitionLine.tscn")

# State
var _current_state_machine: BaseStateMachine
var _selected_ui_node: StateNode
var _selected_ui_transition: TransitionLine
var _pending_ui_transition: TransitionLine

var _state_node_currently_picking: StateNode

func _ready() -> void:
	_update_unavailable_modal()


#TODO: MAKE "MAKE ENTRY POINT" ACTION ON POPUP MENU TO CHANGE THE STATEMACHINE'S ENTRY POINT AND SHOW IT ON STATENODE WITH A HIGHLIGH?
#region Actions


func load_state_machine(state_machine: BaseStateMachine) -> void:
	if not state_machine or not _current_state_machine_label:
		return

	_current_state_machine = state_machine
	_current_state_machine_label.text = state_machine.name
	_update_unavailable_modal()


func _add_state_node() -> void:
	# Add node to state machine
	var new_state_node: BaseState = _base_state_node_prefab.instantiate()
	_current_state_machine.add_child(new_state_node)
	
	# Add node to graph
	var new_state_ui_node: StateNode = _ui_state_node_prefab.instantiate()
	new_state_ui_node.state = new_state_node

	new_state_ui_node.left_clicked.connect(_on_node_left_clicked)
	new_state_ui_node.pick_state_requested.connect(_display_pick_script_popup_menu)

	add_child(new_state_ui_node)
	var local_menu_pos: Vector2 = get_global_mouse_position() - global_position
	new_state_ui_node.position_offset = (local_menu_pos + scroll_offset) / zoom


func _delete_state_node() -> void:
	if _selected_ui_node:
		_current_state_machine.remove_child(_selected_ui_node.state)
		_selected_ui_node.left_clicked.disconnect(_on_node_left_clicked)
		_selected_ui_node.delete()


func _start_creating_transition() -> void:
	if not _selected_ui_node:
		return

	if not _selected_ui_node.state or _selected_ui_node.state.get_script() == BaseState:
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
	_pending_ui_transition.left_clicked.connect(_on_transition_line_left_clicked)
	_cleanup_transition_creation()
	

func _delete_transition(transition_line: TransitionLine) -> void:
	if not transition_line:
		return

	if transition_line.origin_state: # TODO: DELETE TRANSITION FROM HERE
		pass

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
			_delete_state_node()
			
	
func _on_node_selected(state_node: StateNode) -> void:
	_deselect_all()

	_selected_ui_node = state_node
	_selected_ui_node.highlight()


func _on_node_deselected(node: Node) -> void:
	if node == _selected_ui_node:
		_deselect_current_node()


#endregion


#region Custom Events


# NOTE: try to use _on_node_selected as much as possible
func _on_node_left_clicked(state_node: StateNode) -> void:
	if _is_creating_transition() and _pending_ui_transition.origin_state != state_node:
		_finish_creating_transition(state_node)


func _on_transition_line_left_clicked(line: TransitionLine) -> void:
	_fsmg_editor.edit(line)
	_deselect_all()
	_selected_ui_transition = line


func _on_pick_script_popup_menu_on_entry_picked(script: Script) -> void:
	if _state_node_currently_picking:
		_state_node_currently_picking.on_state_script_picked(script)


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
			_add_state_node()


func _on_state_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Add Transition
			_start_creating_transition()
		1: # Rename State
			if _selected_ui_node:
				_selected_ui_node.start_rename()
		2: # Delete State
			_delete_state_node()


func _on_transition_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Delete Transition
			pass


#endregion


#region Helpers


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


#endregion
