@icon("res://addons/FSMG/assets/icons/transition_icon.svg")
extends Resource
class_name Transition

# TODO: CANNOT EXPORT THIS NODES, MAKE CUSTOM EDITOR?
var action: BaseAction
var condition: bool
var next_state: BaseState