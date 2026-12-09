extends Node
class_name BaseStateMachine

@export_category("Settings")
@export var entry_point: BaseState
@export var current_state: BaseState


func _ready() -> void:
	if not current_state:
		print("Null entry_point for BaseStateMachine named '{0}'".format([name]))
		return

	current_state = entry_point
	current_state.on_enter(self)

func _process(delta: float) -> void:
	if not current_state:
		return
		
	var next_state: BaseState = current_state.run(self)

	if not next_state or next_state == current_state:
		return

	if current_state:
		current_state.on_exit(self)
		
	next_state.on_enter(self)
	current_state = next_state
