extends Node

signal rush_started()
signal rush_ended()

@export var time_until_first_rush: float
@export var rush_cooldown: float
@export var rush_duration: float

@onready var start_timer: Timer = get_node("StartTimer")
@onready var rush_timer: Timer = get_node("RushTimer")


func _ready() -> void:
	rush_started.connect(func(): SignalBus.rush_started.emit(rush_duration))
	rush_ended.connect(SignalBus.rush_ended.emit)
	start_timer.wait_time = time_until_first_rush
	start_timer.start()


func _on_start_timer_timeout() -> void:
	rush_started.emit()
	rush_timer.wait_time = rush_duration
	rush_timer.start()


func _on_rush_timer_timeout() -> void:
	rush_ended.emit()
	start_timer.wait_time = rush_cooldown
	start_timer.start()
