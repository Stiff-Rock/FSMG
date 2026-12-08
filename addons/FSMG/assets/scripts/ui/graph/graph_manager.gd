@tool
extends GraphEdit

@export_category("Own References")
@export var _graph_popup_menu: PopupMenu
@export var _state_popup_menu: PopupMenu
@export var _transition_popup_menu: PopupMenu
@export var _transition_lines_container: Control
@export var _custom_inspector: EditorInspector

@onready var state_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/StateNode.tscn")
@onready var transition_line_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/TransitionLine.tscn")

# State
var _selected_node: Node # TODO: MAKE ARRAY OF SELECTED, IF SOME IS RE-SELECTED, DO NOT ADD BUT HAVE A LAST_SELECTED VARIABLE
var _selected_transition: TransitionLine
var _pending_transition: TransitionLine


func _add_state_node() -> void:
	var new_state_node: StateNode = state_node_prefab.instantiate()

	new_state_node.left_clicked.connect(_on_node_left_clicked)

	add_child(new_state_node)

	var local_menu_pos: Vector2 = get_global_mouse_position() - global_position
	new_state_node.position_offset = (local_menu_pos + scroll_offset) / zoom


func _delete_state_node() -> void:
	if _selected_node:
		_selected_node.left_clicked.disconnect(_on_node_left_clicked)
		_selected_node.delete()


func _start_creating_transition() -> void:
	if not _selected_node:
		return

	
	if _is_creating_transition():
		_delete_transition(_pending_transition)


	_pending_transition = transition_line_prefab.instantiate()
	_transition_lines_container.add_child(_pending_transition)

	_pending_transition.tree_exited.connect(_cleanup_transition_creation)

	_pending_transition.init(_selected_node, self)
	

func _finish_creating_transition(destination_node: StateNode) -> void:
	_pending_transition.origin_state.add_transition(_pending_transition)
	_pending_transition.add_destination(destination_node)
	_pending_transition.left_clicked.connect(_on_transition_line_left_clicked)
	_cleanup_transition_creation()
	

func _delete_transition(transition_line: TransitionLine) -> void:
	if not transition_line:
		return

	if transition_line.origin_state: # TODO: DELETE TRANSITION FROM HERE
		pass

	transition_line.queue_free()
	_cleanup_transition_creation()


#region Graph Events


func _on_gui_input(event: InputEvent) -> void:
	if not event.is_pressed():
		return

	if event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		_deselect_all()

	if event is InputEventKey and event.keycode == Key.KEY_DELETE:
		_delete_state_node()


func _on_node_selected(node: Node) -> void:
	_deselect_all()
	_selected_node = node
	_selected_node.highlight()


func _on_node_deselected(node: Node) -> void:
	if node == _selected_node:
		_deselect_current_node()


func _on_delete_nodes_request(nodes: Array[StringName]) -> void:
	print("_on_delete_nodes_request: ", nodes.size())


#endregion


#region Custom Events

# NOTE: try to use _on_node_selected as much as possible
func _on_node_left_clicked(node: StateNode) -> void:
	if _is_creating_transition() and _pending_transition.origin_state != node:
		_finish_creating_transition(node)


func _on_transition_line_left_clicked(line: TransitionLine) -> void:
	_custom_inspector.edit(line)
	_deselect_all()
	_selected_transition = line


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
			if _selected_node:
				_selected_node.start_rename()
		2: # Delete State
			_delete_state_node()


func _on_transition_popup_menu_id_pressed(id: int) -> void:
	match id:
		0: # Delete Transition
			pass


#endregion


#region Helpers


func _deselect_all() -> void:
	_deselect_current_node()
	_deselect_current_transition()


func _deselect_current_node() -> void:
	if _selected_node:
		_selected_node.unhighlight()
		_selected_node = null


func _deselect_current_transition() -> void:
	if _selected_transition:
		_custom_inspector.edit(null)
		_selected_transition.unhighlight()
		_selected_transition = null

	
func _clicked_graph_edit() -> bool:
	return get_viewport().gui_get_hovered_control() is GraphEdit


func _cleanup_transition_creation() -> void:
	_pending_transition = null


func _is_creating_transition() -> bool:
	return _pending_transition != null


#endregion