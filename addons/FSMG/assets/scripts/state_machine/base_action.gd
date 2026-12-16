@icon("res://addons/FSMG/assets/icons/action_icon.svg")
extends Node
class_name BaseAction

# Virtual methods for child scripts to override, use super to call parent functions

func check(owner: BaseStateMachine) -> bool:
	return false