@tool
extends GraphNode
class_name StateNode

@export_category("Settings")
@export_color_no_alpha var slot_color: Color = Color.SKY_BLUE

@export_category("References")
@export var _editor_resource_picker: EditorResourcePicker
@export var _place_holder_label: Label

@onready var _action_field_prefab: PackedScene = preload("res://addons/FSMG/assets/prefabs/action_field.tscn")

# State
var state: BaseState
var _action_fields: Array[ActionField]


signal actions_reindexed(state_node: StateNode, deleted_slot: int)


func _ready() -> void:
	set_slot(0, true, 0, slot_color, false, 0, slot_color)


func add_transition(port_index: int, to_state: BaseState) -> void:
	if state == null:
		return

	var new_transition: Transition = Transition.new()
	new_transition.action = _get_action_resource(port_index)
	new_transition.resource_name = new_transition.action.resource_name
	new_transition.condition = false
	new_transition.next_state = to_state

	_append_transition(new_transition, _get_action_field(port_index))


func delete_transition(port_index: int, to_state: BaseState) -> void:
	var action: BaseAction = _get_action_resource(port_index)
	var condition: bool = _get_action_field(port_index).get_condition()

	for transition in state.transitions:
		if transition.action == action and transition.condition == condition and transition.next_state == to_state:
			_get_action_field(port_index).delete_transition(transition)
			break


#region Events


func _on_state_resource_changed(resource: Resource) -> void:
	_clear_action_fields()

	if resource is not BaseState:
		_editor_resource_picker.edited_resource = null
		title = "NewState"
		return

	state = resource as BaseState
	title = _default_if_empty(state.get_script().get_global_name(), "NewState")

	for transition in state.transitions:
		_add_action_field(transition)


func _on_add_transition_btn_pressed() -> void:
	_add_action_field(null)


#endregion


#region UI Actions


func _add_action_field(transition: Transition) -> void:
	var action_field: ActionField = _action_field_prefab.instantiate() as ActionField

	action_field.on_action_picker_resource_changed.connect(func(x): print("ACTIONFIELD ACTION_RESOURCE CHANGED: ", x))
	action_field.on_delete.connect(_delete_action_field)

	if transition:
		action_field.set_action_resource(transition.action)
		action_field.set_condition(transition.condition)

	_action_fields.append(action_field)
	add_child(action_field)

	var index: int = _place_holder_label.get_index()
	move_child(action_field, index)
	set_slot(index, false, 0, slot_color, true, 0, slot_color)

	_toggle_action_placeholder()


func _delete_action_field(action_field: ActionField) -> void:
	var deleted_index: int = action_field.get_index()
	clear_slot(deleted_index)
	_action_fields.erase(action_field)
	remove_child(action_field)
	action_field.queue_free()
	reset_size()

	_delete_all_transitions_from_action(action_field)

	_reindex_action_fields(deleted_index)

	_toggle_action_placeholder()


func _reindex_action_fields(deleted_index: int) -> void:
	# Re-index action fields that where positioned after the deleted one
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
	actions_reindexed.emit(self, deleted_slot)


#endregion


#region Helpers


func _clear_action_fields() -> void:
	for action_field in _action_fields.duplicate():
		_delete_action_field(action_field)
	_action_fields.clear()


func _default_if_empty(str: String, default: String) -> String:
	return str if not str.is_empty() else default


func _toggle_action_placeholder() -> void:
	_place_holder_label.visible = _action_fields.size() <= 0


func _get_action_field(port_index: int) -> ActionField:
	return _action_fields[port_index - 1]


func _get_action_resource(port_index: int) -> BaseAction:
	return _get_action_field(port_index).action


func _append_transition(new_transition: Transition, action_field: ActionField):
	var new_transitions: Array[Transition] = []
	new_transitions.assign(state.transitions)
	new_transitions.append(new_transition)
	state.transitions = new_transitions

	action_field.add_transition(new_transition)


func _delete_transition(transition: Transition):
	var new_transitions: Array[Transition] = []
	new_transitions.assign(state.transitions)
	new_transitions.erase(transition)
	state.transitions = new_transitions


func _delete_all_transitions_from_action(deleted_action_field: ActionField) -> void:
	for deleted_transition in deleted_action_field.transitions:
		_delete_transition(deleted_transition)


#endregion


func delete() -> void:
	state.transitions = []
	queue_free()
