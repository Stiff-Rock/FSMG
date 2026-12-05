@tool
extends GraphElement
class_name StateNode

@export_category("Own References")
@export var _state_node_label: Label
@export var _rename_field: Control
@export var _rename_line_edit: LineEdit
@export var _highlight_panel: Panel


# State
var _is_creating_transition: bool


func _ready() -> void:
	_unhighlight()


func add_transition(transition_line: TransitionLine) -> void:
	_is_creating_transition = true

	transition_line.tree_exited.connect(func(): _is_creating_transition = false)
	transition_line.linked_transition.connect(_finish_creating_transition)

	add_child(transition_line)
	transition_line.init(self)


func link_transition(transition_line: TransitionLine) -> void:
	add_child(transition_line)
	transition_line.init(self)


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


func _on_node_selected() -> void:
	_highlight()


func _on_node_deselected() -> void:
	_unhighlight()


func _on_editor_resource_picker_resource_changed(resource: Resource) -> void:
	if not resource:
		return

	_state_node_label.text = resource.resource_name


func _on_state_name_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		var mouse_event = event as InputEventMouseButton
		if mouse_event.button_index == MouseButton.MOUSE_BUTTON_LEFT and mouse_event.double_click:
			start_rename()


func _on_rename_btn_pressed() -> void:
	_rename()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			selected = true
			(get_parent() as GraphEdit).show_state_popup(get_screen_position() + get_local_mouse_position())

		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			# TODO: SHOOT UP THE LEFT CLICKED EVENT AND THEN IF ITS MAKING A TRANSITION 
			# (WHICH SHOULD BE A STATE TRACKED BY GRAPH MANAGER, NOT HERE), LINK IT AND FINISH
			pass


#endregion


#region Helpers


func _highlight() -> void:
	_highlight_panel.show()


func _unhighlight() -> void:
	_highlight_panel.hide()


func _toggle_rename_ui(active: bool) -> void:
	_state_node_label.visible = !active
	_rename_field.visible = active


#endregion


func _finish_creating_transition(transition_line: TransitionLine):
	_is_creating_transition = false
	transition_line.linked_transition.disconnect(_finish_creating_transition)


func delete() -> void:
	queue_free()