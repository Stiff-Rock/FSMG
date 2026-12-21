@icon("res://addons/FSMG/assets/icons/state_icon.svg")
extends Node
class_name BaseState
    
# Data
var _state_machine: BaseStateMachine
var _transitions: Array[Transition]


func _ready() -> void:
    _state_machine = get_parent() as BaseStateMachine

    # Add _transitions
    for i in get_child_count():
        var child = get_child(i)
        if child is Transition:
            _transitions.append(child)


#region Virtual methods


func on_enter() -> void:
    pass


func on_exit() -> void:
    pass


func update(delta: float) -> BaseState:
    return check_transitions()


func physics_update(delta: float) -> void:
    pass


func handle_input(event: InputEvent) -> void:
    pass


#endregion


func check_transitions() -> BaseState:
    for trans in _transitions:
        if not trans.action.check():
            continue
        return trans.next_state
    return null
