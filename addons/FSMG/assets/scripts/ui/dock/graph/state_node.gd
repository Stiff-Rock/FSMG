@tool
extends GraphElement
class_name StateNode

@export_category("Own References")
@export var _state_node_label: Label
@export var _rename_field: Control
@export var _rename_line_edit: LineEdit
@export var _highlight_panel: Panel
@export var _pick_state_script_btn: Button

# Events
signal left_clicked(node: StateNode)
signal pick_state_requested(node: StateNode)

# State
var base_state: BaseState
var transitions: Array[TransitionLine]


func _ready() -> void:
	unhighlight()


func init(tree_state_node: BaseState) -> void:
	self.base_state = tree_state_node
	_set_ui_labels(tree_state_node.get_script())


func add_transition(transition_line: TransitionLine) -> void:
	base_state.transitions = FSMGUtils.add_to_readonly_array(
		base_state.transitions, 
		transition_line.transition
	)


func delete_transition(transition_line: TransitionLine) -> void:
	base_state.transitions = FSMGUtils.remove_from_readonly_array(
		base_state.transitions, 
		transition_line.transition
	)


func start_rename() -> void:
	_rename_line_edit.edit()
	_toggle_rename_ui(true)


func _rename() -> void:
	if not _rename_line_edit.text.is_empty():
		_state_node_label.text = _rename_line_edit.text

	_rename_line_edit.unedit()
	_rename_line_edit.clear()
	_toggle_rename_ui(false)


#region Events


func _on_pick_state_btn_pressed() -> void:
	pick_state_requested.emit(self)


func on_state_script_picked(resource: Resource) -> void:
	if resource:
		_set_ui_labels(resource as Script)


func _on_state_name_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		var mouse_event = event as InputEventMouseButton
		if mouse_event.button_index == MouseButton.MOUSE_BUTTON_LEFT and mouse_event.double_click:
			start_rename()
			accept_event()


func _on_rename_btn_pressed() -> void:
	_rename()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			selected = true
			_get_graph().show_state_popup(get_screen_position() + get_local_mouse_position())
			accept_event()

		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			left_clicked.emit(self)


#endregion


#region Helpers


func highlight() -> void:
	_highlight_panel.show()


func unhighlight() -> void:
	_highlight_panel.hide()


func _toggle_rename_ui(active: bool) -> void:
	_state_node_label.visible = !active
	_rename_field.visible = active


func _get_graph() -> GraphManager:
	return get_parent() as GraphManager


func _set_ui_labels(script: Script) -> void:
	var file_string: String = script.resource_path.get_file()
	var file_name: String = file_string.get_basename()

	_state_node_label.text = file_name
	_pick_state_script_btn.text = file_string

	if base_state.get_script() != script:
		base_state.name = file_name
		base_state.set_script(script)


#endregion


func delete() -> void:
	queue_free()
