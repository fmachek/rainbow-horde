class_name DeathFadeRect
extends ColorRect

signal fade_in_finished()

const FADE_IN_DURATION: float = 3.0

var _alpha_tween: Tween


func _ready() -> void:
	fade_in_finished.connect(SignalBus.death_fade_in_finished.emit)
	SignalBus.player_died.connect(show)
	SignalBus.player_died.connect(_fade_in)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE and _alpha_tween:
			skip_fade_in()


func skip_fade_in() -> void:
	if _alpha_tween:
		_alpha_tween.kill()
	modulate.a = 1.0
	fade_in_finished.emit()


func _fade_in() -> void:
	if _alpha_tween:
		_alpha_tween.kill()
	modulate.a = 0.0
	var final_alpha: float = 1.0
	_alpha_tween = create_tween()
	_alpha_tween.tween_property(self, "modulate:a", final_alpha, FADE_IN_DURATION)
	_alpha_tween.tween_callback(fade_in_finished.emit)
