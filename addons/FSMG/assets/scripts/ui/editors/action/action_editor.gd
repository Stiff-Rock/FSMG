@tool
extends Control
class_name ActionEditor

@export_category("References")
@export var _fsmg_editor: FSMGEditor
@export var _empty_indicator_label: Label
@export var _actions_vbox: VBoxContainer

const _ENTRY_PREFAB: PackedScene = preload("res://addons/FSMG/assets/prefabs/ActionEditorEntry.tscn")

# State
var _action_entries: Dictionary[ActionEditorEntry, BaseAction]
var _selected_entry: ActionEditorEntry


func _add_action(base_action_script: Script) -> void:
	var sm: BaseStateMachine = FSMGUtils.current_state_machine
	if not sm:
		return

	var new_base_action: Node = Node.new()
	new_base_action.set_script(base_action_script)
	new_base_action.name = base_action_script.resource_path.get_file().get_basename()
	FSMGUtils.add_child_to_tree(sm, new_base_action)
	update_action_list()


func _delete_action() -> void:
	if not _selected_entry:
		return
	
	var base_action: BaseAction = _action_entries[_selected_entry]
	if not base_action:
		return

	# TODO: DELETE THIS ACTION FROM ALL THE TRANSITIONS THAT USE IT
	_get_state_machine().remove_child(base_action)

	_action_entries.erase(_selected_entry)
	_selected_entry.queue_free()
	_selected_entry = null

	_update_empty_indicator()


func _select_entry(entry: ActionEditorEntry) -> void:
	if not entry or _selected_entry == entry:
		return

	if _selected_entry:
		_selected_entry.unhighlight()

	_selected_entry = entry
	entry.highlight()


#region Events


func _on_add_action_btn_pressed() -> void:
	_fsmg_editor.open_fsmg_pick_popup_menu(FSMGUtils.FSMGPickType.ACTION_SCRIPT, _add_action)


func _on_delete_action_btn_pressed() -> void:
	_delete_action()


func _on_gui_input(event: InputEvent) -> void:
	if FSMGUtils.is_left_click(event):
		if _selected_entry:
			_selected_entry.unhighlight()
			_selected_entry = null


func _enter_tree() -> void:
	if not _fsmg_editor or not _fsmg_editor.fsmg_manager:
		return

	if not _fsmg_editor.fsmg_manager.current_state_machine_changed.is_connected(update_action_list):
		_fsmg_editor.fsmg_manager.current_state_machine_changed.connect(update_action_list)


func _exit_tree() -> void:
	if not _fsmg_editor or not _fsmg_editor.fsmg_manager:
		return

	if _fsmg_editor.fsmg_manager.current_state_machine_changed.is_connected(update_action_list):
		_fsmg_editor.fsmg_manager.current_state_machine_changed.disconnect(update_action_list)


#endregion


#region UI


func update_action_list() -> void:
	if not _get_state_machine():
		return

	_clear_entries()
	for i in _get_state_machine().get_child_count():
		var child = _get_state_machine().get_child(i)
		if child is BaseAction:
			_add_entry(child)
	_update_empty_indicator()

	
func _add_entry(base_action: BaseAction):
	var new_action_entry: ActionEditorEntry = _ENTRY_PREFAB.instantiate()
	new_action_entry.set_action(base_action)

	new_action_entry.selected.connect(_select_entry)

	_action_entries[new_action_entry] = base_action
	_actions_vbox.add_child(new_action_entry)
	_update_empty_indicator()


func _clear_entries() -> void:
	for entry: Label in _action_entries.values():
		entry.queue_free()
	_action_entries.clear()


func _update_empty_indicator() -> void:
	_empty_indicator_label.visible = _action_entries.size() <= 0


func _get_state_machine() -> BaseStateMachine:
	return FSMGUtils.current_state_machine


#endregion