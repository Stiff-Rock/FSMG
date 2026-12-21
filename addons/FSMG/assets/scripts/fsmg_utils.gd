@tool
extends Node

var current_state_machine: BaseStateMachine

const BASE_STATE_SCRIPT: Script = preload("res://addons/FSMG/assets/scripts/state_machine/base_state.gd")
const BASE_ACTION_SCRIPT: Script = preload("res://addons/FSMG/assets/scripts/state_machine/base_action.gd")

enum FSMGPickType {STATE_SCRIPT, ACTION_SCRIPT, STATE_NODE, ACTION_NODE}

const FSM_BASE_SCRIPTS: Dictionary[FSMGPickType, Script] = {
	FSMGPickType.STATE_SCRIPT: BASE_STATE_SCRIPT,
	FSMGPickType.ACTION_SCRIPT: BASE_ACTION_SCRIPT,
}


func inherits_from(script: Script, base_script: Script, ignore_first = false) -> bool:
	if not script or not base_script:
		return false

	var current: Script = script if not ignore_first else script.get_base_script()
	while current != null:
		if current == base_script:
			return true
		current = current.get_base_script()

	return false


func add_child_to_tree(parent: Node, child: Node, make_first: bool = false):
	parent.add_child(child)
	if parent.owner:
		child.owner = parent.owner

	if make_first:
		parent.move_child(child, 0)


func is_left_click(event: InputEvent) -> bool:
	return event.is_pressed() and event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_LEFT


func is_right_click(event: InputEvent) -> bool:
	return event.is_pressed() and event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_RIGHT


func is_key_press(event: InputEvent, key_type: Key) -> bool:
	return event.is_pressed() and event is InputEventKey and event.keycode == key_type