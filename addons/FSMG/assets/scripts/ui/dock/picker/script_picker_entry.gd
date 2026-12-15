@tool
extends MarginContainer
class_name ScriptPickerEntry

@export_category("References")
@export var btn: Button

# State
var _script: Script

func init(script: Script) -> void:
	_script = script
	btn.text = script.resource_path.get_file()
	reset_size()


func get_associated_script() -> Script:
	return _script