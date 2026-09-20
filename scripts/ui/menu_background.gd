class_name MenuBackground
extends ColorRect

const START_R: float = 0.0
const START_G: float = 0.0
const START_B: float = 1.0
const MODULATE_TWEEN_TIME: float = 3.0

var current_step: int = 2
var _modulate_tween: Tween


func _ready() -> void:
	modulate = Color(START_R, START_G, START_B)
	tween_modulate()


func tween_modulate() -> void:
	if _modulate_tween:
		_modulate_tween.kill()
	_modulate_tween = create_tween()
	
	var final_modulate: Color = modulate
	
	if current_step == 1:
		if modulate.r == 0.0:
			final_modulate.r = 1.0
		else:
			final_modulate.r = 0.0
	elif current_step == 2:
		if modulate.g == 0.0:
			final_modulate.g = 1.0
		else:
			final_modulate.g = 0.0
	else:
		if modulate.b == 0.0:
			final_modulate.b = 1.0
		else:
			final_modulate.b = 0.0
	
	_modulate_tween.tween_property(
		self,
		"modulate",
		final_modulate,
		MODULATE_TWEEN_TIME
	)
	_modulate_tween.tween_callback(tween_modulate) # Tween loops here
	
	if current_step == 3:
		current_step = 1
	else:
		current_step += 1
