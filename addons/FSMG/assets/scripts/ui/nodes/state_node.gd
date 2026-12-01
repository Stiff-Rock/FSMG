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
	transition_field.name = "TransitionField(%s)" % _transition_fields.size()

	transition_field.on_changed.connect(func(x): print("TRANSITION FIELD CHANGED: ", x))
	transition_field.on_delete.connect(_delete_transition_field)

	if transition:
		transition_field.set_action_resource(transition.action)

	_transition_fields.append(transition_field)
	add_child(transition_field)

	var index: int = _place_holder_label.get_index()
	move_child(transition_field, index)
	set_slot(index, false, 0, slot_color, true, 0, slot_color)

	_toggle_transition_placeholder()


func _delete_transition_field(transition_field: TransitionField) -> void:
	var deleted_index: int = transition_field.get_index()
	clear_slot(deleted_index)
	_transition_fields.erase(transition_field)
	remove_child(transition_field)
	transition_field.queue_free()
	reset_size()

	# Re-index transition fields that where positioned after the deleted one
	for i in range(deleted_index, _place_holder_label.get_index()):
		var old_slot: int = i + 1
		var new_slot: int = i
		clear_slot(old_slot)
		set_slot(new_slot, false, 0, slot_color, true, 0, slot_color)

	# SELF NOTE: Slots in the connection map are indexed based on the ports that ARE actually active
	# --GraphNodeExample--
	# element_1 -> slot (index 0)
	# element_2 -> no slot
	# element_3 -> slot (index 1)

	var slot_index_offset = 2
	var deleted_slot = deleted_index - slot_index_offset
	transitions_reindexed.emit(self, deleted_slot)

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


#endregion
