@tool
extends EditorInspectorPlugin


signal open_fsmg_requested(state_machine: BaseStateMachine)


func _can_handle(object: Object) -> bool:
	return object is BaseStateMachine


func _parse_begin(object: Object) -> void:
	if object is not BaseStateMachine:
		return

	var container: MarginContainer = MarginContainer.new()
	container.add_theme_constant_override("margin_bottom", 12)

	# Add the open_fsmg button
	var open_fsmg_btn: Button = Button.new()
	open_fsmg_btn.text = "Open FSMG"
	open_fsmg_btn.pressed.connect(func() -> void:
		open_fsmg_requested.emit(object)
	)
	container.add_child(open_fsmg_btn)

	add_custom_control(container)