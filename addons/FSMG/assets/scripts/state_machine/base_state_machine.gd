@icon("res://addons/FSMG/assets/icons/state_machine_icon.svg")
extends Node
class_name BaseStateMachine

@export_category("Settings")
@export var entry_point: BaseState
var current_state: BaseState

@export_subgroup("Features")
@export var handle_physics: bool = true
@export var handle_input: bool = true


func _ready() -> void:
	if not entry_point:
		print("Null entry_point for BaseStateMachine named '{0}'".format([name]))
		return
	
	_change_state(entry_point)

	set_physics_process(handle_physics)
	set_process_input(handle_input)


func _process(delta: float) -> void:
	if not current_state:
		return

	var next_state: BaseState = current_state.update(delta)
	_change_state(next_state)


func _physics_process(delta: float) -> void:
	if not handle_physics or not current_state:
		return

	current_state.physics_update(delta)


func _input(event: InputEvent) -> void:
	if not handle_input or not current_state:
		return
		
	current_state.handle_input(event)


func _change_state(new_state: BaseState) -> void:
	if not new_state or current_state == new_state:
		return

	if current_state:
		current_state.on_exit()
		
	current_state = new_state
	current_state.on_enter()