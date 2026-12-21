@tool
extends Control
class_name FSMGPicker

@export_category("References")
@export var _entries_vbox_container: VBoxContainer
@export var _scroll_container: ScrollContainer
@export var _margin_container: MarginContainer
@export var _empty_indicator_label: Label

const ENTRY_PREFAB: PackedScene = preload("res://addons/FSMG/assets/prefabs/picker/FSMGPickerEntry.tscn")

# Script search
var entries: Array[FSMGPickerEntry]

# State
var _current_callable: Callable


func _ready() -> void:
	hide()


func display(target_type: FSMGUtils.FSMGPickType, on_select_callback: Callable) -> void:
	print("display")
	if not Engine.is_editor_hint():
		return

	_current_callable = on_select_callback
	_clear_entries()

	if FSMGUtils.FSM_BASE_SCRIPTS.has(target_type):
		_load_scripts(target_type)
	else:
		_load_nodes(target_type)

	print("entries: ", entries.size())
	_empty_indicator_label.visible = entries.is_empty()
	_recalculate_size()
	show()


func _load_scripts(target_type: FSMGUtils.FSMGPickType):
	var base_script: Script = FSMGUtils.FSM_BASE_SCRIPTS[target_type]
	var root: EditorFileSystemDirectory = EditorInterface.get_resource_filesystem().get_filesystem()
	_scan_dir_recursive(root, base_script)


func _load_nodes(target_type: FSMGUtils.FSMGPickType):
	var sm: BaseStateMachine = FSMGUtils.current_state_machine
	if not sm:
		return

	var node_type: Variant
	match target_type:
		FSMGUtils.FSMGPickType.STATE_NODE:
			node_type = BaseState
		FSMGUtils.FSMGPickType.ACTION_NODE:
			node_type = BaseAction

	if not node_type:
		return

	for child: Node in sm.get_children():
		if is_instance_of(child, node_type):
			_add_entry(child)


func close():
	_current_callable = Callable()
	hide()


func _add_entry(data: Variant) -> void:
	var new_entry: FSMGPickerEntry = ENTRY_PREFAB.instantiate()
	new_entry.init(data)
	new_entry._btn.pressed.connect(func(): _on_entry_pressed(new_entry))

	_entries_vbox_container.add_child(new_entry)
	entries.append(new_entry)


func _on_entry_pressed(entry: FSMGPickerEntry) -> void:
	if _current_callable.is_null():
		return
	_current_callable.call(entry.get_data())
	close()


#region Helpers


func _scan_dir_recursive(dir: EditorFileSystemDirectory, base_script) -> void:
	# Add matching scripts in the provided dir
	for i in dir.get_file_count():
		if dir.get_file_type(i) == "GDScript":
			var script: Script = load(dir.get_file_path(i))
			if FSMGUtils.inherits_from(script, base_script, true):
				_add_entry(script)
	
	# Also scan each subdirectory in the provided dir
	for i in dir.get_subdir_count():
		_scan_dir_recursive(dir.get_subdir(i), base_script)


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
