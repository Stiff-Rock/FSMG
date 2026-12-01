@tool
extends Resource
class_name BaseState

@export_category("Configuration")
@export var transitions: Array[Transition] = []

func on_enter(owner: BaseStateMachine) -> void:
    pass


func run(owner: BaseStateMachine) -> BaseState:
    for transition in transitions:
        if transition.action.check(owner) == transition.condition:
            return transition.next_state
    return null


func on_exit(owner: BaseStateMachine) -> void:
    pass