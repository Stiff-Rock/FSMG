@tool
extends Container
class_name NodeContextMenu

@export_category("References")
@export var rename_state_btn: Button
@export var remove_state_btn: Button

# State
var is_open: bool = false


func _ready() -> void:
	visible = false

func _on_rename_state_btn_pressed(callback: Callable):
	rename_state_btn.pressed.connect(_add_callback(callback))


func _on_remove_state_btn_pressed(callback: Callable):
	remove_state_btn.pressed.connect(_add_callback(callback))


func open(mouse_position: Vector2) -> void:
	global_position = mouse_position
	visible = true
	is_open = true


func close() -> void:
	visible = false
	is_open = false


func _add_callback(callback: Callable) -> Callable:
	return func():
		callback.call()
		close()
