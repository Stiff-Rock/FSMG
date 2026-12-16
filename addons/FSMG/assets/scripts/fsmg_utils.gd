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


func add_to_readonly_array(array: Array, element) -> Array:
	var new_array: Array = array.duplicate()
	new_array.append(element)
	return new_array


func remove_from_readonly_array(array: Array, element) -> Array:
	var new_array: Array = array.duplicate()
	new_array.erase(element)
	return new_array