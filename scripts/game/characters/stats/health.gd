class_name Health
extends Node
## Represents a character's health.
##
## A maximum and current value is used, the current value cannot exceed the maximum.
## The current value regenerates over time. Regeneration is paused while
## the current value is equal to the maximum value and is resumed when
## the current value falls below the maximum value. It is also resumed
## if the maximum value changes and the current value must catch up.

## Emitted when the value of [member current] changes.
signal current_changed(new_current: int)
## Emitted when the value of [member maximum] changes.
signal maximum_changed(new_maximum: int)
## Emitted when the value of [member regeneration_tick] changes.
signal regeneration_tick_changed(new: float)
## Emitted when the value of [member regeneration_amount] changes.
signal regeneration_amount_changed(new: int)

## [member regeneration_tick] cannot be lower than this value.
const MIN_REGEN_TICK: float = 0.1

## Time between regeneration ticks in seconds.
@export var regeneration_tick: float = 1.0: set = set_regeneration_tick
## Amount of health regenerated on each tick.
@export var regeneration_amount: int = 1: set = set_regeneration_amount

## [member current] cannot be higher than this value.
var maximum: int = 100: set = set_maximum
## Current health, cannot be lower than 0 or higher than [member maximum].
var current: int = maximum: set = set_current

## Used to time regeneration ticks. Its wait time is
## set to [member regeneration_tick].
@onready var regen_timer: Timer = get_node("RegenerationTimer")


func _ready() -> void:
	maximum_changed.connect(_on_maximum_changed)
	current_changed.connect(_on_current_changed)
	regeneration_tick_changed.connect(_update_regen_timer_wait_time)
	_update_regen_timer_wait_time(regeneration_tick)


## Subtracts [param amount] from [member current]. If the result is
## lower than 0, [member current] is set to 0. Returns the amount of damage
## which was actually taken (for example, if the character only has 10 HP but
## [param amount] is 20, the result is not 20, but 10).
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


func _on_regeneration_timer_timeout() -> void:
	if current == 0:
		return
	current += regeneration_amount
