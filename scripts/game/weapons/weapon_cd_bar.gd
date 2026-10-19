extends ProgressBar

var _tween: Tween


func _on_weapon_cooldown_started(duration: float) -> void:
	if _tween:
		_tween.kill()
	value = 0.0
	show()
	_tween = create_tween()
	_tween.tween_property(self, "value", max_value, duration)
	_tween.tween_callback(hide)


func _on_weapon_cooldown_ended() -> void:
	if _tween:
		_tween.kill()
	hide()


func _on_weapon_attack_color_changed(new_color: ColorArea.AttackColor) -> void:
	var color: Color = ColorArea.SPRITE_COLORS[new_color]
	get_theme_stylebox("fill").bg_color = color


func _on_weapon_paused_cooldown() -> void:
	if _tween:
		if _tween.is_running():
			_tween.pause()


func _on_weapon_resumed_cooldown() -> void:
	if _tween:
		if _tween.is_valid():
			_tween.play()
