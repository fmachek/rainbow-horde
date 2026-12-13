class_name DefaultButton
extends Button

const NORMAL_SCALE := Vector2.ONE
const HOVER_SCALE := Vector2(1.025, 1.025)
const SCALE_TWEEN_DURATION: float = 0.05

var _scale_tween: Tween


func _on_mouse_entered() -> void:
	if disabled:
		return
	if _scale_tween:
		_scale_tween.kill()
	offset_transform_scale = NORMAL_SCALE
	_scale_tween = create_tween()
	_scale_tween.tween_property(self, "offset_transform_scale", HOVER_SCALE, SCALE_TWEEN_DURATION)


func _on_mouse_exited() -> void:
	if _scale_tween:
		_scale_tween.kill()
	if not disabled:
		offset_transform_scale = HOVER_SCALE
	_scale_tween = create_tween()
	_scale_tween.tween_property(self, "offset_transform_scale", NORMAL_SCALE, SCALE_TWEEN_DURATION)
