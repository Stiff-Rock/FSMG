@tool
extends Node
class_name FSMG_InputManager

signal on_left_click(event: InputEventMouseButton)
signal on_right_click(event: InputEventMouseButton)
signal on_f2_pressed(event: InputEventKey)

func _unhandled_input(event: InputEvent) -> void:
	print("event: ", event.as_text())
	# Mouse Events (Left and Right Click)
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			on_left_click.emit(event)
		elif event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			on_right_click.emit(event)
	# Keyboard events
	elif event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_F2:
			on_f2_pressed.emit(event)