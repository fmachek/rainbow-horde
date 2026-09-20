class_name EnemySpawnLight
extends PointLight2D

const FINAL_ENERGY: float = 0.8
const EXPLOSION_ENERGY: float = 2.0
const EXPLOSION_FADE_OUT_DURATION: float = 0.5

var _energy_tween: Tween


func play_tweens(increase_duration: float) -> void:
	tween_intensity(0.0, FINAL_ENERGY, increase_duration)
	_energy_tween.tween_callback(play_light_explosion)


func play_light_explosion() -> void:
	energy = EXPLOSION_ENERGY
	play_fade_out()


func play_fade_out() -> void:
	tween_intensity(energy, 0.0, EXPLOSION_FADE_OUT_DURATION)
	_energy_tween.tween_callback(queue_free)


func tween_intensity(start: float, final: float, duration: float) -> void:
	if _energy_tween:
		_energy_tween.kill()
	_energy_tween = create_tween()
	energy = start
	_energy_tween.tween_property(self, "energy", final, duration)
