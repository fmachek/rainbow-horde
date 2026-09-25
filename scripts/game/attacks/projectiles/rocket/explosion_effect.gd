class_name ExplosionEffect
extends Node2D

const START_ALPHA: float = 0.5
const FADE_OUT_DURATION: float = 0.25

var radius: float = 20.0
var color: Color = Color.WHITE

var _alpha_tween: Tween


func _ready() -> void:
	modulate.a = START_ALPHA
	_fade_out()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)


func _fade_out() -> void:
	_alpha_tween = create_tween()
	_alpha_tween.tween_property(self, "modulate:a", 0.0, FADE_OUT_DURATION)
	_alpha_tween.tween_callback(queue_free)
