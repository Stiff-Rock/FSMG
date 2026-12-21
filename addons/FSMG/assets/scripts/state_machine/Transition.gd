@tool
@icon("res://addons/FSMG/assets/icons/transition_icon.svg")
extends Node
class_name Transition

@export var action: BaseAction:
    set(new_action):
        action = new_action
        _on_transition_edited()


@export var condition: bool:
    set(new_condition):
        condition = new_condition
        _on_transition_edited()


@export var next_state: BaseState:
    set(new_next_state):
        next_state = new_next_state
        _on_transition_edited()


func _init() -> void:
    name = "NewTransition"


func _on_transition_edited() -> void:
    if not Engine.is_editor_hint() or not action or not next_state:
        return

    name = "On {0} ({1}) -> {2}".format([action.name, condition, next_state.name])