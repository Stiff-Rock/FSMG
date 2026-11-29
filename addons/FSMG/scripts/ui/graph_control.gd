@tool
extends GraphEdit

@export_category("References")
@export var _input_manager: FSMG_InputManager
@export var _graph_context_menu: GraphContextMenu
@export var _state_context_menu: NodeContextMenu

@export var _rename_state_popup: RenameNodePopup

const _state_node_prefab = preload("res://addons/FSMG/prefabs/state_node.tscn")

# State
var selected_node: GraphNode


#region Set-Up


func _ready() -> void:
	_setup_input_listeners()
	_setup_graph_context_menu()
	_setup_node_context_menu()
	_rename_state_popup.on_ok_btn_pressed(_rename_state)


func _exit_tree() -> void:
	_unsubscribe_signals()


func _setup_input_listeners() -> void:
	_input_manager.on_left_click.connect(_handle_left_click)
	_input_manager.on_right_click.connect(_handle_right_click)
	_input_manager.on_f2_pressed.connect(_handle_f2)


func _setup_graph_context_menu() -> void:
	_graph_context_menu._on_add_state_btn_pressed(_add_state)


func _setup_node_context_menu() -> void:
	_state_context_menu._on_rename_state_btn_pressed(_open_rename_state_pupup)
	_state_context_menu._on_remove_state_btn_pressed(_remove_state)


func _unsubscribe_signals() -> void:
	if not _input_manager:
		return
		
	if _input_manager.on_left_click.is_connected(_handle_left_click):
		_input_manager.on_left_click.disconnect(_handle_left_click)

	if _input_manager.on_right_click.is_connected(_handle_right_click):
		_input_manager.on_right_click.disconnect(_handle_right_click)

	if _input_manager.on_f2_pressed.is_connected(_handle_f2):
		_input_manager.on_f2_pressed.disconnect(_handle_f2)
	

#endregion


#region Input


func _handle_f2(event: InputEventKey) -> void:
	if selected_node:
		_open_rename_state_pupup()


func _handle_left_click(event: InputEventMouseButton) -> void:
	_try_close_rename_popup()

	_close_graph_cm()
	_close_state_cm()
	_check_selected_node()

	if _clicked_graph_node_label() and event.double_click:
		_open_rename_state_pupup()


func _handle_right_click(event: InputEventMouseButton) -> void:
	_try_close_rename_popup()

	if _clicked_graph_edit():
		_close_state_cm()
		_graph_context_menu.open(_get_mouse_pos())
	elif _clicked_graph_node() or _clicked_graph_node_label():
		_close_graph_cm()
		_state_context_menu.open(_get_mouse_pos())
		selected_node.selected = true


#endregion


#region UI Actions


func _add_state() -> void:
	var node_instance: GraphNode = _state_node_prefab.instantiate()
	add_child(node_instance)

	var local_menu_pos: Vector2 = _graph_context_menu.global_position - global_position
	node_instance.position_offset = (local_menu_pos + scroll_offset) / zoom


func _remove_state() -> void:
	if selected_node:
		selected_node.queue_free()


func _rename_state() -> void:
	selected_node.title = _rename_state_popup.get_text()


func _open_rename_state_pupup() -> void:
	if not selected_node:
		return
		
	var offset_pos: Vector2 = selected_node.global_position

	var yPadding = 10
	offset_pos.y -= _rename_state_popup.size.y + yPadding
	_rename_state_popup.open(offset_pos)


func _try_close_rename_popup() -> void:
	if _clicked_rename_state_popup():
		return
	_rename_state_popup.close()

func _close_graph_cm() -> void:
	if _graph_context_menu.is_open:
		_graph_context_menu.close()


func _close_state_cm() -> void:
	if _state_context_menu.is_open:
		_state_context_menu.close()

#endregion


#region Helpers


func _check_selected_node() -> void:
	if not _clicked_graph_node():
		selected_node = null
	else:
		selected_node


func _left_click_pressed(event: InputEventMouseButton) -> bool:
	return event.button_index == MouseButton.MOUSE_BUTTON_LEFT


func _right_click_pressed(event: InputEventMouseButton) -> bool:
	return event.button_index == MouseButton.MOUSE_BUTTON_RIGHT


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


#endregion
