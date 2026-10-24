class_name DamageArea
extends AttackArea

@export var damage_per_tick: int = 1
@export var crit_chance: float = 0.0
@export var total_ticks: int = 5
@export var time_per_tick: float = 1.0

var _tick_count: int = 0

@onready var tick_timer: Timer = $TickTimer


func _ready() -> void:
	super()
	tick_timer.wait_time = time_per_tick
	tick_timer.start()


func deal_damage(target: Character) -> void:
	target.take_damage(damage_per_tick, crit_chance)


func _handle_character(character: Character) -> void:
	if _tick_count == total_ticks:
		return
	if character.team != team:
		if character is Enemy:
			if character.receiving_attack_color == color:
				deal_damage(character)
		else:
			deal_damage(character)


func _on_tick_timer_timeout() -> void:
	var bodies: Array[Node2D] = area.get_overlapping_bodies()
	for body in bodies:
		if body is Character:
			_handle_character(body)
	_tick_count += 1
	if _tick_count == total_ticks:
		_fade_out()
	else:
		tick_timer.start()


func _fade_out() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.tween_callback(queue_free)
