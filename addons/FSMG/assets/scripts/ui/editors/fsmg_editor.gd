@tool
extends PanelContainer
class_name FSMGEditor

@export_category("External References")
@export var fsmg_manager: FSMGManager
@export var _pick_script_popup_menu: FSMGPicker

@export_category("Internal References")
@export var _transition_editor: TransitionEditor


# State
var _dragging := false
var _drag_offset := Vector2.ZERO


func _ready() -> void:
	_clamp_position(position) # TODO: THIS CLAMP DOES NOT WORK CORRECTLY


func edit_transitionn(transition_line: UITransitionLine):
	if not transition_line or not transition_line.transition:
		return
		
	_clamp_position(position) # TODO: THIS CLAMP DOES NOT WORK CORRECTLY
	_transition_editor.edit(transition_line)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_drag_offset = get_local_mouse_position()
			accept_event()
		elif _dragging:
			_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_clamp_position(get_global_mouse_position())


func open_fsmg_pick_popup_menu(target_type: FSMGUtils.FSMGPickType, callback: Callable) -> void:
	_pick_script_popup_menu.display(target_type, callback)


func _clamp_position(new_pos: Vector2) -> void:
	# TODO: THIS CLAMP DOES NOT WORK CORRECTLY WHEN USING 'POSITION'
	var target_pos: Vector2 = position + (new_pos - (global_position + _drag_offset))
	var parent_size: Vector2 = get_parent_area_size()

	var max_x: float = maxf(0.0, parent_size.x - size.x)
	var max_y: float = maxf(0.0, parent_size.y - size.y)

	position = Vector2(
		clampf(target_pos.x, 0.0, max_x),
		clampf(target_pos.y, 0.0, max_y)
	)

	accept_event()