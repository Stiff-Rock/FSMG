@tool
extends MarginContainer
class_name FSMGPickerEntry

@export_category("References")
@export var _btn: Button
@export var _script_icon: DPITexture
@export var _state_icon: DPITexture
@export var _action_icon: DPITexture

# State
var _data: Variant

func init(data: Variant) -> void:
	_data = data
	
	if data is Script:
		_btn.icon = _script_icon
		_btn.text = data.resource_path.get_file()
	else:
		_btn.text = data.name
		if is_instance_of(data, BaseState):
			_btn.icon = _state_icon
		elif is_instance_of(data, BaseAction):
			_btn.icon = _action_icon

	reset_size()


func get_data() -> Variant:
	return _data