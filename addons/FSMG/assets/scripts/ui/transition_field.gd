@tool
extends Node
class_name TransitionField

@export_category("Own References")
@export var resource_picker: EditorResourcePicker
@export var delete_btn: Button

signal on_changed(transition_field: TransitionField)
signal on_delete(transition_field: TransitionField)


func set_action_resource(action_resource: BaseAction) -> void:
	pass


func _on_delete_btn_pressed() -> void:
	on_delete.emit(self)