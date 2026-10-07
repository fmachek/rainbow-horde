class_name EnemySpawner
extends Node2D

signal spawned_enemy(enemy: Enemy)

const AttackColor = ColorArea.AttackColor
const LIGHT_SCENE: PackedScene = preload(
	"res://scenes/game/characters/enemies/enemy_spawn_light.tscn"
)
const SPAWNS_PER_LEVEL_INCREASE: int = 5
const LEVEL_INCREASE_ON_RUSH: int = 3

@export var enemy_scenes: Array[PackedScene]
@export var first_base_spawn_time: float = 5.0
@export var first_spawn_time_variability: float = 4.0
@export var base_spawn_time: float = 10.0
@export var base_spawn_time_variability: float = 5.0

var spawn_count: int = 0
var enemy_level: int = 1
var spawn_time: float
var spawn_time_variability: float

var _has_triggered: bool = false
var _next_color: AttackColor

@onready var spawn_timer: Timer = get_node("SpawnTimer")


func _ready() -> void:
	spawn_time = base_spawn_time
	spawn_time_variability = base_spawn_time_variability
	_next_color = _pick_random_color()
	randomize_spawn_time()
	spawn_timer.start()
	_create_light(_next_color, spawn_timer.wait_time)


func spawn_enemy() -> void:
	var enemy_scene: PackedScene = enemy_scenes.pick_random()
	var enemy: Enemy = enemy_scene.instantiate()
	(func(): enemy.level.current_level = enemy_level).call_deferred()
	enemy.global_position = global_position
	enemy.receiving_attack_color = _next_color
	spawn_count += 1
	if spawn_count % SPAWNS_PER_LEVEL_INCREASE == 0:
		enemy_level += 1
	spawned_enemy.emit(enemy)
	_next_color = _pick_random_color()
	_create_light(_next_color, spawn_timer.wait_time)


func randomize_spawn_time() -> void:
	if not is_instance_valid(spawn_timer):
		return
	var variability: float
	var new_spawn_time: float
	if _has_triggered:
		variability = randf_range(
			-spawn_time_variability,
			spawn_time_variability
		)
		new_spawn_time = spawn_time + variability
	else:
		variability = randf_range(
			-first_spawn_time_variability,
			first_spawn_time_variability
		)
		new_spawn_time = spawn_time + variability
	spawn_timer.wait_time = new_spawn_time


func _pick_random_color() -> AttackColor:
	var usable_colors: Array[AttackColor] = [
		AttackColor.RED,
		AttackColor.GREEN,
		AttackColor.BLUE,
		AttackColor.YELLOW
	]
	var color_number: int = randi_range(0, len(usable_colors) - 1)
	var color: AttackColor = color_number as AttackColor
	return color


func _create_light(attack_color: AttackColor, increase_time: float) -> void:
	var light: EnemySpawnLight = LIGHT_SCENE.instantiate()
	light.color = ColorArea.SPRITE_COLORS[attack_color]
	add_child(light)
	(func(): light.global_position = global_position).call_deferred()
	light.play_tweens(increase_time)


func _on_spawn_timer_timeout() -> void:
	if not _has_triggered:
		_has_triggered = true
	randomize_spawn_time()
	spawn_timer.start()


func _on_rush_started() -> void:
	enemy_level += SPAWNS_PER_LEVEL_INCREASE
	spawn_time = base_spawn_time / 2.0
	spawn_time_variability = base_spawn_time_variability / 4.0


func _on_rush_ended() -> void:
	spawn_time = base_spawn_time
	spawn_time_variability = base_spawn_time_variability
