@tool
extends GraphEdit

@export_category("Own References")
@export var _graph_popup_menu: PopupMenu
@export var _state_popup_menu: PopupMenu
@export var _transition_popup_menu: PopupMenu

@onready var state_node_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/StateNode.tscn")
@onready var transition_line_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/TransitionLine.tscn")

# State
var _selected_node: Node # TODO: MAKE ARRAY OF SELECTED, IF SOME IS RE-SELECTED, DO NOT ADD BUT HAVE A LAST_SELECTED VARIABLE


func _add_state_node() -> void:
	var new_state_node = state_node_prefab.instantiate()
	add_child(new_state_node)

	var local_menu_pos: Vector2 = get_global_mouse_position() - global_position
	new_state_node.position_offset = (local_menu_pos + scroll_offset) / zoom


func _delete_state_node() -> void:
	if _selected_node:
		_selected_node.delete()


func _add_transition() -> void:
	if not _selected_node: 
		return
	
	_selected_node.add_transition(transition_line_prefab.instantiate())


func _delete_transition() -> void:
	pass


#region Graph Events


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	if from_node != to_node:
		connect_node(from_node, from_port, to_node, to_port)


func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
		disconnect_node(from_node, from_port, to_node, to_port)


func _on_node_deselected(node: Node) -> void:
	if node == _selected_node:
		_selected_node = null


func _on_node_selected(node: Node) -> void:
	_selected_node = node


func _on_delete_nodes_request(nodes: Array[StringName]) -> void:
	print("_on_delete_nodes_request: ", nodes.size())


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
			_add_transition()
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


func _clicked_graph_edit() -> bool:
	return get_viewport().gui_get_hovered_control() is GraphEdit


#endregion