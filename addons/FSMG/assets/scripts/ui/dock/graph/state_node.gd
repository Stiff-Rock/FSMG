@tool
extends GraphElement
class_name StateNode

@export_category("Own References")
@export var _state_node_label: Label
@export var _rename_field: Control
@export var _rename_line_edit: LineEdit
@export var _highlight_panel: Panel


signal left_clicked(node: StateNode)


# State
var transitions: Array[TransitionLine]


func _ready() -> void:
	unhighlight()


func add_transition(transition: TransitionLine) -> void:
	pass


func delete_transition() -> void:
	pass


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


func _on_editor_resource_picker_resource_changed(resource: Resource) -> void:
	if not resource:
		return

	_state_node_label.text = resource.resource_name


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


#endregion


func delete() -> void:
	queue_free()

