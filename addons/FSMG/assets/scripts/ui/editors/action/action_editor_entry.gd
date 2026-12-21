@tool
extends Control
class_name ActionEditorEntry

@export_category("References")
@export var _label: Label
@export var _highlight_border: Control

# Signals
signal selected(entry: ActionEditorEntry)

# State
var _action: BaseAction


func set_action(action: BaseAction) -> void:
	_action = action
	_label.text = action.get_script().resource_path.get_file().get_basename()


func get_action() -> BaseAction:
	return _action


func _on_gui_input(event: InputEvent) -> void:
	if FSMGUtils.is_left_click(event):
		selected.emit(self)


func _on_change_name_btn_pressed() -> void:
	# TODO: ActionEditorEntry _on_change_name_btn_pressed
	pass


func highlight() -> void:
	_highlight_border.show()


func unhighlight() -> void:
	_highlight_border.hide()
