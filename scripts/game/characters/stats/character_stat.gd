class_name CharacterStat
extends Node
## Represents a [Character]'s stat, which has a minimum, maximum and
## current value.
##
## [member value] cannot be lower than [member minimum] or higher than
## [member maximum].

## Emitted when [member minimum] changes.
signal minimum_changed(new_min: int)
## Emitted when [member maximum] changes.
signal maximum_changed(new_max: int)
## Emitted when [member value] changes.
signal value_changed(new_value: int)

## Name of the stat.
@export var stat_name: String = "Stat"
## The stat cannot be lower than this value.
@export var minimum: int = 0: set = set_minimum
## The stat cannot exceed this value.
@export var maximum: int = 100: set = set_maximum
## Current value.
@export var value: int: set = set_value


func _ready() -> void:
	minimum_changed.connect(_on_minimum_changed)
	maximum_changed.connect(_on_maximum_changed)


#region setters
func set_value(new_value: int) -> void:
	if new_value >= minimum and new_value <= maximum:
		value = new_value
		value_changed.emit(new_value)


func set_minimum(new_value: int) -> void:
	if new_value >= maximum:
		return
	minimum = new_value
	minimum_changed.emit(new_value)


func set_maximum(new_value: int) -> void:
	if new_value <= minimum:
		return
	maximum = new_value
	maximum_changed.emit(new_value)
#endregion


func _on_minimum_changed(new_min: int) -> void:
	if value < new_min:
		value = new_min


func _on_maximum_changed(new_max: int) -> void:
	if value < new_max:
		value = new_max
