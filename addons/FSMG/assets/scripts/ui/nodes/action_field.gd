@tool
extends Node
class_name ActionField

@export_category("Own References")
@export var _resource_picker: EditorResourcePicker
@export var _condition_check_box: CheckBox
@export var _delete_btn: Button

signal on_transition_changed(transition: Transition)
signal on_action_picker_resource_changed(transition_field: ActionField)
signal on_delete(transition_field: ActionField)

# State
var action: BaseAction
var _transitions: Array[Transition] = []

# TODO: CONNECT SIGNAL OF EXTENRALLY CHANGED OF NEW TRANSITIONS
func add_transition(new_transition: Transition) -> void:
	var new_transitions: Array[Transition] = []
	new_transitions.assign(_transitions)
	new_transitions.append(new_transition)
	_transitions = new_transitions


func delete_transition(new_transition: Transition) -> void:
	var new_transitions: Array[Transition] = []
	new_transitions.assign(_transitions)
	new_transitions.erase(new_transition)
	_transitions = new_transitions


func delete_all_transitions() -> void:
	_transitions = []


#region Events


func _on_action_resource_changed(transition: Transition) -> void:
	on_transition_changed.emit(transition)


func _on_editor_resource_picker_resource_changed(resource: Resource) -> void:
	self.action = resource
	on_action_picker_resource_changed.emit(self)


func _on_condition_check_box_toggled(toggled_on: bool) -> void:
	for transition in _transitions:
		transition.condition = toggled_on


func _on_delete_btn_pressed() -> void:
	on_delete.emit(self)


#endregion


#region Getters and Setters


func set_action_resource(action_resource: BaseAction) -> void:
	self.action = action_resource
	_resource_picker.edited_resource = action_resource


func set_condition(value: bool) -> void:
	_condition_check_box.button_pressed = value


func get_condition() -> bool:
	return _condition_check_box.button_pressed


#endregion