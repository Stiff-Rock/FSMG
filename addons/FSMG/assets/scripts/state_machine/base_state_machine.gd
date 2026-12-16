@icon("res://addons/FSMG/assets/icons/state_machine_icon.svg")
extends Node
class_name BaseStateMachine

# TODO: MAKE SEPPARATE STATE MACHINE PLUGIN?

@export_category("Settings")
@export var entry_point: BaseState
var current_state: BaseState

@export_subgroup("Features")
@export var auto_check_transitions: bool = true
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

	current_state.update(delta)

	if auto_check_transitions:
		_change_state(current_state.check_transitions())


func _physics_process(delta: float) -> void:
	if handle_physics and current_state:
		current_state.physics_update(delta)


func _input(event: InputEvent) -> void:
	if handle_input and current_state:
		current_state.handle_input(event)


func _change_state(new_state: BaseState) -> void:
	if not new_state or current_state == new_state:
		return

	if current_state:
		current_state.on_exit()
		
	current_state = new_state
	current_state.on_enter()