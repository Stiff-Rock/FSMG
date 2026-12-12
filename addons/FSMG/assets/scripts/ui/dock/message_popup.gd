@tool
extends PanelContainer
class_name MessagePopup

@export_category("Settings")
@export var _fade_duration: float = 0.5
@export var _message_duration: float = 5.0

@export_category("References")
@export var _left_progress_bar: ProgressBar
@export var _right_progress_bar: ProgressBar
@export var _message_label: Label

# State
var _fade_in_tween: Tween
var _fade_out_tween: Tween
var _progress_bars_tween: Tween


func _ready() -> void:
	hide()


func show_message(text: String) -> void:
	_message_label.text = text
	reset_size()

	_left_progress_bar.value = 100
	_right_progress_bar.value = 100

	if _fade_in_tween == null:
		if not _fade_out_tween:
			modulate.a = 0.0
			show()
		else:
			_fade_out_tween.kill()

		_fade_in_tween = _fade_alpha(1.0)

	if _progress_bars_tween:
		_progress_bars_tween.kill()
	_progress_bars_tween = create_tween().set_parallel(true)
	_progress_bars_tween.tween_property(_left_progress_bar, "value", 0.0, _message_duration)
	_progress_bars_tween.tween_property(_right_progress_bar, "value", 0.0, _message_duration)
	await _progress_bars_tween.finished
	_progress_bars_tween = null
	_fade_in_tween = null

	_fade_out_tween = _fade_alpha(0.0)
	_fade_out_tween.finished.connect(_end_message)


func _fade_alpha(target: float) -> Tween:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "modulate:a", target, _fade_duration)
	return tween


func _end_message() -> void:
	_fade_out_tween = null
	hide()


func _on_close_button_pressed() -> void:
	_stop_tween(_fade_in_tween)
	_stop_tween(_fade_out_tween)
	_stop_tween(_progress_bars_tween)
	
	modulate.a = 0.0
	hide()


func _stop_tween(tween: Tween) -> void:
	if tween:
		tween.kill()
		tween = null
