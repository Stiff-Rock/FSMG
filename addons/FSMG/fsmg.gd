@tool
extends EditorPlugin

var _dock: EditorDock
var _inspector: EditorInspectorPlugin


func _enter_tree() -> void:
	_add_dock()
	_add_inspector()


func _add_dock() -> void:
	var dock_scene = preload("res://addons/FSMG/fsmg_dock.tscn").instantiate()
	_dock = EditorDock.new()
	_dock.add_child(dock_scene)

	_dock.title = "FSM Graph"
	_dock.icon_name = "AnimationTreeDock"

	_dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	_dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL | EditorDock.DOCK_LAYOUT_FLOATING
	add_dock(_dock)


func _add_inspector() -> void:
	_inspector = preload("res://addons/FSMG/assets/scripts/ui/editor/custom_inspector.gd").new() as EditorInspectorPlugin
	add_inspector_plugin(_inspector)


func _exit_tree():
	if _dock:
		remove_dock(_dock)
		_dock.queue_free()

	if _inspector:
		remove_inspector_plugin(_inspector)

