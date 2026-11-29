@tool
extends EditorPlugin

var dock: EditorDock

const AUTOLOAD_NAME = "FSMG_InputManager"


func _enter_tree() -> void:
	var dock_scene = preload("res://addons/FSMG/fsmg_dock.tscn").instantiate()
	dock = EditorDock.new()
	dock.add_child(dock_scene)

	dock.title = "FSM Graph"
	dock.icon_name = "AnimationTreeDock"

	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL | EditorDock.DOCK_LAYOUT_FLOATING
	add_dock(dock)


func _exit_tree():
	remove_dock(dock)
	dock.queue_free()