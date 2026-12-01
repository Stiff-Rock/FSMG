@tool
extends Container
class_name GraphContextMenu

@export_category("References")
@export var add_state_btn: Button

# State
var is_open: bool = false


func _ready() -> void:
	visible = false


func _on_add_state_btn_pressed(callback: Callable):
	add_state_btn.pressed.connect(_add_callback(callback))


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
