@tool
extends EditorInspectorPlugin


var TransitionEditor: PackedScene = preload("res://addons/FSMG/assets/prefabs/editor/TransitionEditor.tscn")


func _can_handle(object: Object) -> bool:
	return object is TransitionLine 


func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if name == "transition":
		var editor := TransitionEditor.instantiate()
		if editor:
			add_property_editor(name, editor)
			return true
		return false

	return true