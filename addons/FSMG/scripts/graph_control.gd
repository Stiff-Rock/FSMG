extends Control

@export_category("Own References")
@export var _graph_context_menu: GraphContextMenu
@export var _node_context_menu: NodeContextMenu

const _graph_node_prefab = preload("res://addons/FSMG/prefabs/graph_node.tscn")

# State
var selected_node: GraphNode

func _ready() -> void:
	_setup_graph_context_menu()
	_setup_node_context_menu()


func _setup_graph_context_menu() -> void:
	_graph_context_menu._on_add_state_btn_pressed(_add_state)


func _setup_node_context_menu() -> void:
	_node_context_menu._on_remove_state_btn_pressed(_remove_state)


func _gui_input(event: InputEvent) -> void:
	# Mouse click (Left or Right)
	if event is InputEventMouseButton and event.is_pressed():
		if _left_click_pressed(event):
			_close_graph_cm()
			_close_node_cm()
			selected_node = null

		if _right_click_pressed(event):
			if _clicked_GraphEdit():
				_close_node_cm()
				_graph_context_menu.open(event.position)

			if _clicked_GraphNode():
				_close_graph_cm()
				_node_context_menu.open(event.position)
				selected_node.selected = true


func _add_state() -> void:
	var node_instance: GraphNode = _graph_node_prefab.instantiate()
	add_child(node_instance)
	node_instance.position_offset = _graph_context_menu.global_position


func _remove_state() -> void:
	if selected_node:
		selected_node.queue_free()


#region Helpers

func _close_graph_cm() -> void:
	if _graph_context_menu.is_open:
		_graph_context_menu.close()

func _close_node_cm() -> void:
	if _node_context_menu.is_open:
		_node_context_menu.close()

func _left_click_pressed(event: InputEventMouseButton) -> bool:
	return event.button_index == MouseButton.MOUSE_BUTTON_LEFT


func _right_click_pressed(event: InputEventMouseButton) -> bool:
	return event.button_index == MouseButton.MOUSE_BUTTON_RIGHT


func _clicked_GraphEdit() -> bool:
	return get_viewport().gui_get_hovered_control() is GraphEdit


func _clicked_GraphNode() -> bool:
	var control = get_viewport().gui_get_hovered_control() 

	var clicked_graph_node = false

	if control is GraphNode: 
		selected_node = control
		clicked_graph_node = true
	elif control.get_parent() is GraphNode:
		selected_node = control.get_parent()
		clicked_graph_node = true

	return clicked_graph_node


#endregion