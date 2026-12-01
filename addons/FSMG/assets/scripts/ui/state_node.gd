@tool
extends GraphNode
class_name StateNode

@export_category("Settings")
@export_color_no_alpha var slot_color: Color = Color.SKY_BLUE

@export_category("References")
@export var _editor_resource_picker: EditorResourcePicker
@export var _place_holder_label: Label

@onready var _transition_field_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/transition_field.tscn")

var _transition_fields: Array[TransitionField]


signal transitions_reindexed(state_node: StateNode, deleted_slot: int)


func _ready() -> void:
	set_slot(0, true, 0, slot_color, false, 0, slot_color)


#region Events


func _on_editor_resource_picker_resource_changed(resource: Resource) -> void:
	_clear_transition_fields()

	if resource is not BaseState:
		_editor_resource_picker.edited_resource = null
		title = "NewState"
		return
	var state: BaseState = resource as BaseState
	title = _default_if_empty(state.get_script().get_global_name(), "NewState")

	for transition in state.transitions:
		_add_transition_field(transition)


func _on_add_transition_btn_pressed() -> void:
	_add_transition_field(null)


#endregion


func _add_transition_field(transition: Transition) -> void:
	var transition_field: TransitionField = _transition_field_prefab.instantiate() as TransitionField

	transition_field.on_changed.connect(func(x): print("TRANSITION FIELD CHANGED: ", x))
	transition_field.on_delete.connect(_delete_transition_field)

	if transition:
		transition_field.set_action_resource(transition.action)

	_transition_fields.append(transition_field)
	add_child(transition_field)

	var index: int = _get_last_transition_field_index()
	move_child(transition_field, index)
	set_slot(index - 1, false, 0, slot_color, true, 0, slot_color)

	_toggle_transition_placeholder()

# TODO: TRANSITION LINES DRAW INCORRECTLY AFTER CHANGING ZOOM
func _delete_transition_field(transition_field: TransitionField) -> void:
	var deleted_index: int = transition_field.get_index() - 1
	clear_slot(deleted_index)
	_transition_fields.erase(transition_field)
	remove_child(transition_field)
	transition_field.queue_free()

	for i in range(deleted_index, _get_last_transition_field_index()):
		var old_slot: int = i
		var new_slot: int = i
		
		clear_slot(old_slot)
		set_slot(new_slot, false, 0, slot_color, true, 0, slot_color)

	transitions_reindexed.emit(self, deleted_index)

	_toggle_transition_placeholder()


#region Helpers


func _clear_transition_fields() -> void:
	for transition_field in _transition_fields.duplicate():
		_delete_transition_field(transition_field)
	_transition_fields.clear()


func _default_if_empty(str: String, default: String) -> String:
	return str if not str.is_empty() else default


func _toggle_transition_placeholder() -> void:
	_place_holder_label.visible = _transition_fields.size() <= 0


func _get_last_transition_field_index() -> int:
	return get_child_count() - 2


#endregion