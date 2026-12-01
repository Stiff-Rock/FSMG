@tool
extends Node
class_name TransitionField

@export_category("Own References")
@export var _resource_picker: EditorResourcePicker
@export var _delete_btn: Button

signal on_changed(transition_field: TransitionField)
signal on_delete(transition_field: TransitionField)


func set_action_resource(action_resource: BaseAction) -> void:
	_resource_picker.edited_resource = action_resource


func _on_editor_resource_picker_resource_changed(resource: Resource) -> void:
	on_changed.emit(self)


func _on_delete_btn_pressed() -> void:
	on_delete.emit(self)