class_name ColorAreaManager
extends Node2D

signal time_until_swap_changed(new_value: float)
signal area_configuration_generated(next_config: Array[ColorArea])

@export var area_1_position := Vector2(16.0, 20.0)
@export var area_2_position := Vector2(576.0, 20.0)
@export var area_3_position := Vector2(16.0, 324.0)
@export var area_4_position := Vector2(576.0, 324.0)

var swap_time: float

var area_positions: Array[Vector2] = [
	area_1_position,
	area_2_position,
	area_3_position,
	area_4_position
]

var time_until_swap: float: set = set_time_until_swap
var next_configuration: Array[ColorArea] = []

@onready var red_area: ColorArea = $RedArea
@onready var green_area: ColorArea = $GreenArea
@onready var blue_area: ColorArea = $BlueArea
@onready var yellow_area: ColorArea = $YellowArea
@onready var swap_timer: Timer = $SwapTimer

# Current config is RGBY by default
@onready var current_configuration: Array[ColorArea] = [
	red_area,
	green_area,
	blue_area,
	yellow_area
]


func _ready() -> void:
	time_until_swap_changed.connect(
		SignalBus.time_until_color_area_swap_changed.emit
	)
	time_until_swap_changed.connect(_on_time_until_swap_changed)
	area_configuration_generated.connect(SignalBus.area_configuration_generated.emit)
	swap_time = Game.difficulty.zone_swap_time
	time_until_swap = swap_time
	print_configuration()
	move_configuration()
	generate_next_configuration()
	swap_timer.start()


func generate_next_configuration() -> void:
	next_configuration = shuffle_configuration(current_configuration)
	area_configuration_generated.emit(next_configuration)


func swap_to_next_configuration() -> void:
	current_configuration = next_configuration
	print_configuration()
	move_configuration()
	generate_next_configuration()


func shuffle_configuration(configuration: Array[ColorArea]) -> Array[ColorArea]:
	var indices: Array[int] = []
	for i in range(len(configuration)):
		indices.append(i)
	var new_indices: Dictionary[int, int] = {}
	for i in range(2):
		var index_1: int = indices.pick_random()
		indices.erase(index_1)
		var index_2: int = indices.pick_random()
		indices.erase(index_2)
		new_indices[index_1] = index_2
		new_indices[index_2] = index_1
	var new_configuration: Array[ColorArea] = []
	new_configuration.resize(4)
	for original_index: int in new_indices.keys():
		var new_index: int = new_indices[original_index]
		var area: ColorArea = configuration.get(original_index)
		new_configuration.set(new_index, area)
	return new_configuration


func move_configuration() -> void:
	for i in range(len(area_positions)):
		var area: ColorArea = current_configuration.get(i)
		var pos: Vector2 = area_positions.get(i)
		area.global_position = pos


func print_configuration() -> void:
	var output: String = "Color area configuration:"
	var area_amount: int = len(current_configuration)
	for i in range(area_amount):
		var area: ColorArea = current_configuration.get(i)
		output += " " + area.name
		if i < area_amount - 1:
			output += ","
	print(output)


func set_time_until_swap(new_value: float) -> void:
	if time_until_swap == new_value:
		return
	if new_value < 0.0:
		new_value = 0.0
	time_until_swap = new_value
	time_until_swap_changed.emit(new_value)


func _on_swap_timer_timeout() -> void:
	time_until_swap -= swap_timer.wait_time


func _on_time_until_swap_changed(new_value: float) -> void:
	if new_value <= 0.0:
		swap_to_next_configuration()
		time_until_swap = swap_time
