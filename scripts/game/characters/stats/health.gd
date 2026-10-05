class_name Health
extends Node

signal current_changed(new_current: int)
signal maximum_changed(new_maximum: int)
signal regeneration_tick_changed(new: float)
signal regeneration_amount_changed(new: int)

const MIN_REGEN_TICK: float = 0.1

@export var regeneration_tick: float = 1.0: set = set_regeneration_tick
@export var regeneration_amount: int = 1: set = set_regeneration_amount

var maximum: int = 100: set = set_maximum
var current: int = maximum: set = set_current

@onready var regen_timer: Timer = get_node("RegenerationTimer")


func _ready() -> void:
	maximum_changed.connect(_on_maximum_changed)
	current_changed.connect(_on_current_changed)
	regeneration_tick_changed.connect(_update_regen_timer_wait_time)
	_update_regen_timer_wait_time(regeneration_tick)


func take_damage(amount: int) -> int:
	if current - amount >= 0:
		current -= amount
		return amount
	else:
		var damage_taken: int = current # All health is taken
		current = 0
		return damage_taken


#region setters
func set_current(new_value: int) -> void:
	if new_value < 0:
		return
	if new_value > maximum:
		return
	current = new_value
	current_changed.emit(new_value)


func set_maximum(new_value: int) -> void:
	if new_value < 1:
		return
	maximum = new_value
	maximum_changed.emit(new_value)


func set_regeneration_tick(new_value: float) -> void:
	if new_value < MIN_REGEN_TICK:
		return
	regeneration_tick = new_value
	regeneration_tick_changed.emit(new_value)


func set_regeneration_amount(new_value: int) -> void:
	if new_value < 0:
		return
	regeneration_amount = new_value
	regeneration_amount_changed.emit(new_value)
#endregion


func _update_regen_timer_wait_time(new_wait_time: float) -> void:
	if regen_timer.wait_time == new_wait_time:
		return
	regen_timer.stop()
	regen_timer.wait_time = new_wait_time
	if current < maximum:
		regen_timer.start()


func _pause_regeneration() -> void:
	if is_instance_valid(regen_timer):
		if not regen_timer.is_stopped():
			regen_timer.stop()


func _resume_regeneration() -> void:
	if is_instance_valid(regen_timer):
		if regen_timer.is_stopped():
			regen_timer.start()


func _on_maximum_changed(new_maximum: int) -> void:
	if current > new_maximum:
		current = new_maximum
	else:
		_resume_regeneration()


func _on_current_changed(new_current: int) -> void:
	if new_current < maximum:
		_resume_regeneration()
	else:
		_pause_regeneration()


func _on_regeneration_timer_timeout() -> void:
	if current == 0:
		return
	current += regeneration_amount
