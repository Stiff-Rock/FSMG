@icon("res://addons/FSMG/assets/icons/state_icon.svg")
extends Node
class_name BaseState
    
@export_category("Configuration")
@export var transitions: Array[Transition] = []

@onready var _state_machine = get_parent() as BaseStateMachine


#region Virtual methods


func on_enter() -> void:
    pass


func on_exit() -> void:
    pass


func update(delta: float):
    pass


func physics_update(delta: float):
    pass


func handle_input(event: InputEvent):
    pass


#endregion


#region Auxiliar methods


func check_transitions() -> BaseState:
    for transition in transitions:
        if transition.action.check(_state_machine) == transition.condition:
            return transition.next_state
    return null


#endregion