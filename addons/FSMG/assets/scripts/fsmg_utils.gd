@tool
extends Node


func inherits_from(script: Script, base_script: Script) -> bool:
	if not script or not base_script:
		return false

	var current: Script = script.get_base_script()
	while current != null:
		if current == base_script:
			return true
		current = current.get_base_script()

	return false


func add_to_readonly_array(array: Array, element: Node) -> Array:
	return []


func remove_from_readonly_array(array: Array, element: Node) -> Array:
	return []