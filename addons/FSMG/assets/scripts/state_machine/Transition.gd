extends Node
class_name Transition

@export var action: BaseAction
@export var condition: bool
@export var next_state: BaseState


func _init(action: BaseAction = null, condition: bool = false, next_state: BaseState = null) -> void:
    self.action = action
    self.condition = condition
    self.next_state = next_state