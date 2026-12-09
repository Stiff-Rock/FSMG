@tool
extends Control
class_name FSMGDockManager

@export_category("References")
@export var _graph: GraphManager
@export var _editor: FSMGEditor


func set_target_state_machine(traget: BaseStateMachine):
	_graph.load_state_machine(traget)