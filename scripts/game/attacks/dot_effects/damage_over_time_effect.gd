class_name DamageOverTimeEffect
extends Node

signal started()
signal ended()

@export var damage_per_tick: int = 1
@export var total_ticks: int = 5
@export var time_per_tick: float = 0.5
@export var effect_scene: PackedScene

var crit_chance: float = 0.0
var damage_multiplier: float = 1.0
var target_character: Character
var attack_color: ColorArea.AttackColor

var _current_tick: int = 0

@onready var tick_timer: Timer = get_node("TickTimer")


func _ready() -> void:
	if not is_instance_valid(target_character):
		return
	tick_timer.wait_time = time_per_tick
	tick_timer.start()
	started.emit()
	if effect_scene:
		var effect: DoTParticles = effect_scene.instantiate()
		effect.dot = self
		effect.lifetime = time_per_tick
		effect.color = ColorArea.SPRITE_COLORS[attack_color].lightened(0.5)
		target_character.add_child(effect)


func deal_damage() -> void:
	target_character.take_damage(
		damage_per_tick * damage_multiplier,
		crit_chance
	)


func _on_tick_timer_timeout() -> void:
	if _current_tick < total_ticks:
		_current_tick += 1
		deal_damage()
		if _current_tick < total_ticks:
			tick_timer.start()
		else:
			ended.emit()
			queue_free()
