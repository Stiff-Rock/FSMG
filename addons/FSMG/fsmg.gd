@tool
extends EditorPlugin

var _dock: EditorDock
var _FSMG_dock_manager: FSMGDockManager
var _state_machine_editor_plugin: EditorInspectorPlugin


const _UTIL_AUTOLOAD_NAME = "FSMGUtils"

#region Set-Up


# Load
func _enter_tree() -> void:
	_load_fsmg_dock()
	_load_state_machine_inspector()
	_load_editor_selection()


func _load_fsmg_dock() -> void:
	_dock = EditorDock.new()
	_FSMG_dock_manager = preload("res://addons/FSMG/fsmg_dock.tscn").instantiate()
	_dock.add_child(_FSMG_dock_manager)

	_dock.title = "FSM Graph"
	_dock.icon_name = "AnimationTreeDock"

	_dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	_dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL | EditorDock.DOCK_LAYOUT_FLOATING

	add_dock(_dock)


func _load_state_machine_inspector() -> void:
	_state_machine_editor_plugin = preload("res://addons/FSMG/assets/scripts/ui/editors/state_machine_editor.gd").new()
	_state_machine_editor_plugin.open_fsmg_requested.connect(_on_open_fsmg_requested)
	add_inspector_plugin(_state_machine_editor_plugin)


func _load_editor_selection() -> void:
	EditorInterface.get_selection().selection_changed.connect(_on_selection_changed)


# Unload
func _exit_tree() -> void:
	# Remove Dock
	if _dock:
		remove_dock(_dock)
		_dock.queue_free()
	
	# Remove State Machine Editor
	if _state_machine_editor_plugin:
		remove_inspector_plugin(_state_machine_editor_plugin)
	
	# Remove editor selection signal
	var selection := EditorInterface.get_selection()
	if selection and selection.selection_changed.is_connected(_on_selection_changed):
		selection.selection_changed.disconnect(_on_selection_changed)


func _enable_plugin() -> void:
	add_autoload_singleton(_UTIL_AUTOLOAD_NAME, "res://addons/FSMG/assets/scripts/fsmg_utils.gd")


func _disable_plugin() -> void:
	remove_autoload_singleton(_UTIL_AUTOLOAD_NAME)


#endregion


#region Actions


func _on_open_fsmg_requested(target: BaseStateMachine) -> void:
	if not _dock or not _FSMG_dock_manager or not target:
		return

	_FSMG_dock_manager.set_target_state_machine(target)
	_dock.make_visible()


func _on_selection_changed() -> void:
	var selected: Array[Node] = EditorInterface.get_selection().get_selected_nodes()
	if selected.is_empty() or selected[0] is not BaseStateMachine:
		return
		
	_FSMG_dock_manager.set_target_state_machine(selected[0])


#endregion