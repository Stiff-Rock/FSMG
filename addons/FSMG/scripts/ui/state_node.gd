@tool
extends GraphNode
class_name StateNode


func _on_editor_script_picker_resource_changed(resource: Resource) -> void:
	var state_script: Script = resource as Script
	state_script