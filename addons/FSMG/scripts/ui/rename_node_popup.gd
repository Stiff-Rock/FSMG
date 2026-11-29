@tool
extends Container
class_name RenameNodePopup

@export_category("Own References")
@export var _line_edit: LineEdit
@export var _ok_btn: Button


func _ready() -> void:
	visible = false


func open(position: Vector2) -> void:
	global_position = position
	_line_edit.edit()
	visible = true


func close() -> void:
	visible = false
	_line_edit.unedit()
	_line_edit.clear()


func on_ok_btn_pressed(callback: Callable) -> void:
	_ok_btn.pressed.connect(func():
		callback.call()
		close()
	)


func get_text() -> String:
	return _line_edit.text