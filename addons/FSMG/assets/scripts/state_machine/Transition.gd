@tool
extends Resource
class_name Transition

@export var action: BaseAction
@export var condition: bool
@export var next_state: BaseState