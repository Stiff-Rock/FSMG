@tool
extends EditorPlugin

var _dock: EditorDock
var _FSMG_dock_manager: FSMGDockManager
var _state_machine_editor_plugin: EditorInspectorPlugin


func _enter_tree() -> void:
	_load_fsmg_dock()
	_load_state_machine_inspector()


func _load_fsmg_dock():
	_dock = EditorDock.new()
	_FSMG_dock_manager = preload("res://addons/FSMG/fsmg_dock.tscn").instantiate()
	_dock.add_child(_FSMG_dock_manager)

	_dock.title = "FSM Graph"
	_dock.icon_name = "AnimationTreeDock"

	_dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	_dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL | EditorDock.DOCK_LAYOUT_FLOATING

	add_dock(_dock)


func _load_state_machine_inspector():
	_state_machine_editor_plugin = preload("res://addons/FSMG/assets/scripts/ui/editors/state_machine_editor.gd").new()
	_state_machine_editor_plugin.open_fsmg_requested.connect(_on_open_fsmg_requested)
	add_inspector_plugin(_state_machine_editor_plugin)


func _on_open_fsmg_requested(target: BaseStateMachine) -> void:
	if not _dock or not _FSMG_dock_manager or not target:
		return

	_FSMG_dock_manager.set_target_state_machine(target)
	_dock.make_visible()


func _exit_tree():
	# Remove Dock
	if _dock:
		remove_dock(_dock)
		_dock.queue_free()
	
	# Remove State Machine Editor
	if _state_machine_editor_plugin:
		remove_inspector_plugin(_state_machine_editor_plugin)
