@icon("res://addons/FSMG/assets/icons/action_icon.svg")
extends Node
class_name BaseAction

# Data
@onready var _state_machine: BaseStateMachine = get_parent() as BaseStateMachine


# Virtual methods for child scripts to override, use super to call parent functions
func check() -> bool:
	return false