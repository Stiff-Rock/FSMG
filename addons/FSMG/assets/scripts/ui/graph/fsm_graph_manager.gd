@tool
extends GraphEdit

@export_category("References")
@export var _graph_context_menu: GraphContextMenu
@export var _state_context_menu: NodeContextMenu

@export var _rename_state_popup: RenameNodePopup

const _state_node_prefab = preload("res://addons/FSMG/assets/prefabs/state_node.tscn")

# State
var selected_node: StateNode


#region Set-Up


func _ready() -> void:
	_setup_graph_context_menu()
	_setup_node_context_menu()
	_rename_state_popup.on_ok_btn_pressed(_rename_state)


func _setup_graph_context_menu() -> void:
	_graph_context_menu._on_add_state_btn_pressed(_add_state_node)


func _setup_node_context_menu() -> void:
	_state_context_menu._on_rename_state_btn_pressed(_open_rename_state_pupup)
	_state_context_menu._on_remove_state_btn_pressed(_delete_state_node)


#endregion


# TODO: Guardar el gráfico a un archivo resource
# TODO: Suscribirse al changed() de los resources para detectar cambios externos en el gráfico

#region Input


func _gui_input(event: InputEvent) -> void:
	# Mouse Events
	if event is InputEventMouseButton and event.is_pressed():
		if _clicked_rename_state_popup():
			return
		_rename_state_popup.close()

		# Left Click
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			_close_graph_cm()
			_close_state_cm()
			_check_selected_node()

			if _clicked_graph_node_label() and event.double_click:
				_open_rename_state_pupup()
		# Right Click
		elif event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			if _clicked_graph_edit():
				_close_state_cm()
				_graph_context_menu.open(_get_mouse_pos())
			elif _clicked_graph_node() or _clicked_graph_node_label():
				_close_graph_cm()
				_state_context_menu.open(_get_mouse_pos())
				selected_node.selected = true

	# Keyboard events
	elif event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_F2 and selected_node:
			_open_rename_state_pupup()
		elif event.keycode == KEY_DELETE and selected_node:
			_delete_state_node()


#endregion


#region Events


func on_state_node_resource_changed():
	pass


func on_state_node_action_resource_changed():
	pass


#endregion


func _add_state_node() -> void:
	var state_node_instance: StateNode = _state_node_prefab.instantiate()
	add_child(state_node_instance)

	var local_menu_pos: Vector2 = _graph_context_menu.global_position - global_position
	state_node_instance.position_offset = (local_menu_pos + scroll_offset) / zoom

	state_node_instance.actions_reindexed.connect(_on_state_transitions_reindexed)


func _delete_state_node() -> void:
	if selected_node:
		_delete_transitions_to_state(selected_node)
		selected_node.delete()
		selected_node.actions_reindexed.disconnect(_on_state_transitions_reindexed)


func _delete_transitions_to_state(state_node: StateNode) -> void:
	var new_conns: Array[Dictionary] = []
	for conn in get_connection_list():
		if conn["to_node"] == state_node.name:
			_get_state_node(conn["from_node"]).delete_transition(conn["from_port"], state_node.state)
			continue
		new_conns.append(conn)
	set_connections(new_conns)


#region UI Actions


func _on_state_transitions_reindexed(node: StateNode, deleted_slot: int):
	var new_conns: Array[Dictionary] = []
	for conn in get_connection_list():
		if conn["from_node"] == node.name:
			if conn["from_port"] == deleted_slot:
				continue
			elif conn["from_port"] > deleted_slot:
				conn["from_port"] -= 1

		new_conns.append(conn)

	set_connections(new_conns)


func _rename_state() -> void:
	selected_node.title = _rename_state_popup.get_text()


func _open_rename_state_pupup() -> void:
	if not selected_node:
		return
		
	var offset_pos: Vector2 = selected_node.global_position

	var yPadding = 10
	offset_pos.y -= _rename_state_popup.size.y + yPadding
	_rename_state_popup.open(offset_pos)


func _close_graph_cm() -> void:
	if _graph_context_menu.is_open:
		_graph_context_menu.close()


func _close_state_cm() -> void:
	if _state_context_menu.is_open:
		_state_context_menu.close()


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	if from_node != to_node:
		connect_node(from_node, from_port, to_node, to_port)

		var to_state: BaseState = _get_state_node(to_node).state
		_get_state_node(from_node).add_transition(from_port, to_state)


func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	disconnect_node(from_node, from_port, to_node, to_port)

	var to_state: BaseState = _get_state_node(to_node).state
	_get_state_node(from_node).delete_transition(from_port, to_state)


func _on_node_selected(node: Node) -> void:
	selected_node = node


func _on_node_deselected(node: Node) -> void:
	if selected_node == node:
		selected_node = null


#endregion


#region Helpers


func _check_selected_node() -> void:
	if not _clicked_graph_node():
		selected_node = null
	else:
		selected_node


func _clicked_graph_edit() -> bool:
	return get_viewport().gui_get_hovered_control() is GraphEdit


func _clicked_graph_node() -> bool:
	var control = get_viewport().gui_get_hovered_control()
	var has_clicked_graph_node = false

	if control is GraphNode:
		selected_node = control
		has_clicked_graph_node = true

	return has_clicked_graph_node


func _clicked_graph_node_label() -> bool:
	var control = get_viewport().gui_get_hovered_control()
	var clicked_graph_node_label = false

	if control is HBoxContainer and control.get_parent() is GraphNode:
		selected_node = control.get_parent()
		clicked_graph_node_label = true

	return clicked_graph_node_label


func _clicked_rename_state_popup() -> bool:
	return get_viewport().gui_get_hovered_control() is RenameNodePopup


func _get_mouse_pos() -> Vector2:
	return get_viewport().get_mouse_position()


func _get_state_node(node_name: StringName) -> StateNode:
	return get_node_or_null(NodePath(String(node_name))) as StateNode


#endregion
