@tool
extends Control
class_name ScriptPicker

@export_category("References")
@export var _entries_vbox_container: VBoxContainer
@export var _scroll_container: ScrollContainer
@export var _margin_container: MarginContainer
@export var _empty_indicator_label: Label

const ENTRY_PREFAB: PackedScene = preload("res://addons/FSMG/assets/prefabs/picker/ScriptPickerEntry.tscn")

# Events
signal on_script_selected(script: Script)

# Script search
var entries: Array[ScriptPickerEntry]

const BASE_STATE_SCRIPT: Script = preload("res://addons/FSMG/assets/scripts/state_machine/base_state.gd")
const BASE_ACTION_SCRIPT: Script = preload("res://addons/FSMG/assets/scripts/state_machine/base_action.gd")

enum FSMScriptType {STATE, ACTION}

const FSM_BASE_SCRIPTS: Dictionary[FSMScriptType, Script] = {
	FSMScriptType.STATE: BASE_STATE_SCRIPT,
	FSMScriptType.ACTION: BASE_ACTION_SCRIPT,
}


func _ready() -> void:
	hide()


func display(target_type: FSMScriptType) -> void:
	if not Engine.is_editor_hint():
		return

	var base_script: Script = FSM_BASE_SCRIPTS[target_type]
	var root: EditorFileSystemDirectory = EditorInterface.get_resource_filesystem().get_filesystem()

	
	_clear_entries()
	_scan_dir_recursive(root, base_script)
	_empty_indicator_label.visible = entries.is_empty()


	_recalculate_size()
	show()


func _add_entry(script: Script) -> void:
	var new_entry: ScriptPickerEntry = ENTRY_PREFAB.instantiate()
	new_entry.init(script)
	new_entry.btn.pressed.connect(func(): _on_entry_pressed(new_entry))

	_entries_vbox_container.add_child(new_entry)
	entries.append(new_entry)


func _on_entry_pressed(entry: ScriptPickerEntry) -> void:
	on_script_selected.emit(entry.get_associated_script())
	hide()


#region Helpers


func _scan_dir_recursive(dir: EditorFileSystemDirectory, base_script) -> void:
	# Add matching scripts in the provided dir
	for i in dir.get_file_count():
		if dir.get_file_type(i) == "GDScript":
			var script: Script = load(dir.get_file_path(i))
			if _inherits_from(script, base_script):
				_add_entry(script)
	
	# Also scan each subdirectory in the provided dir
	for i in dir.get_subdir_count():
		_scan_dir_recursive(dir.get_subdir(i), base_script)


func _inherits_from(script: Script, base_script: Script) -> bool:
	if not script or not base_script:
		return false

	var current: Script = script.get_base_script()
	while current != null:
		if current == base_script:
			return true
		current = current.get_base_script()

	return false


func _recalculate_size() -> void:
	reset_container_sizes()

	var content_size: Vector2 = _entries_vbox_container.size
	var margin_top = _margin_container.get_theme_constant("margin_top")
	var margin_bottom = _margin_container.get_theme_constant("margin_bottom")
	content_size.y += margin_top + margin_bottom
	
	var max_size = _scroll_container.custom_maximum_size

	var clamped_size: Vector2 = Vector2(
		minf(content_size.x, max_size.x),
		minf(content_size.y, max_size.y)
	)
	_scroll_container.custom_minimum_size = clamped_size
	

func reset_container_sizes() -> void:
	reset_size()
	_entries_vbox_container.reset_size()
	_scroll_container.reset_size()


func _clear_entries() -> void:
	for e in entries:
		_entries_vbox_container.remove_child(e)
		e.queue_free()
	entries.clear()


#endregion
