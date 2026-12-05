extends EditorInspectorPlugin


var TransitionEditor = preload("res://addons/FSMG/assets/prefabs/TransitionEditor.tscn")


func _can_handle(object: Object) -> bool:
	return object is StateNode 


func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if object == BaseAction:
		add_property_editor(name, TransitionEditor.new())
		return true

	return false