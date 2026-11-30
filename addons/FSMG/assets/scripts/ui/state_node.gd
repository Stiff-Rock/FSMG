@tool
extends GraphNode
class_name StateNode

@export_category("Settings")
@export_color_no_alpha var slot_color: Color = Color.SKY_BLUE

@export_category("References")
@export var editor_resource_picker: EditorResourcePicker

var transition_labels: Array[Label]

func _on_editor_resource_picker_resource_changed(resource: Resource) -> void:
	_clear_transition_labels()

	if resource is not IState:
		editor_resource_picker.edited_resource = null
		title = "NewState"
		return

	var state: IState = resource as IState

	title = state.get_script().get_global_name() if state.get_script() else "NewState"

	for i in state.transitions.size():
		var transition: Transition = state.transitions[i]

		var transition_label := Label.new()
		transition_label.name = "{0} transition {1}".format([resource.resource_name, i + 1])
		transition_label.text = transition.action.resource_name
		add_child(transition_label)
		transition_labels.append(transition_label)

		set_slot(i, true, 0, slot_color, true, 0, slot_color)


func _clear_transition_labels() -> void:
	for i in transition_labels.size():
		remove_child(transition_labels[i])
		transition_labels[i].queue_free() 
	transition_labels.clear()