class_name Character
extends CharacterBody2D

#region signals
signal died()
signal critical_chance_changed(new_chance: int)
signal took_damage(amount: int, was_crit: bool)
signal healed(amount: int)
signal level_changed(new_level: int)
#endregion

enum Team {
	PLAYER,
	ENEMY
}

const CRIT_MULTIPLIER: float = 1.5

#region export variables
@export var team: Team
@export var adds_to_kill_count: bool = false
@export var displays_damage_taken: bool = true
@export var base_max_health: int = 100: set = set_base_max_health
@export var base_damage: int = 100 # Percentage-based
@export var movement_speed: float = 300.0
#endregion

var is_dead: bool = false

#region onready variables
@onready var level: Level = get_node("Level")
@onready var stats: Node = get_node("Stats")
@onready var health: Health = stats.get_node("Health")
@onready var dots: Node = health.get_node("DoTs")
@onready var damage: CharacterStat = stats.get_node("Damage")
@onready var crit_chance: CharacterStat = stats.get_node("CriticalChance")
@onready var health_bar: HealthBar = %HealthBar
@onready var level_label: Label = %LevelLabel
@onready var sprite: Sprite2D = get_node("Sprite2D")
#endregion


func _ready() -> void:
	if base_max_health < 1:
		base_max_health = 1
	_scale_stats(level.current_level)
	level_label.text = str(level.current_level)
	
	health.current_changed.connect(_on_current_health_changed)
	health.current_changed.connect(health_bar.update_value)
	health.maximum_changed.connect(health_bar.update_max_value)
	health_bar.update_max_value(health.maximum)
	health_bar.update_value(health.current)
	_update_health_bar_fill()
	
	crit_chance.value_changed.connect(critical_chance_changed.emit)
	
	died.connect(SignalBus.character_died.emit.bind(self))
	took_damage.connect(SignalBus.character_took_damage.emit.bind(self))


func take_damage(amount: int, crit_chance: float) -> void:
	if is_dead:
		return
	if amount <= 0:
		return
	var is_crit: bool = false
	if randf_range(0, 100) < crit_chance:
		is_crit = true
		amount *= CRIT_MULTIPLIER
	var damage_taken: int = health.take_damage(amount)
	print("%s took %d damage." % [name, damage_taken])
	took_damage.emit(damage_taken, is_crit)


func heal(amount: int) -> void:
	health.current += amount
	healed.emit(amount)


func die() -> void:
	is_dead = true
	died.emit()
	queue_free()


func apply_dot(dot: DamageOverTimeEffect) -> void:
	dot.target_character = self
	dots.add_child(dot)


func set_base_max_health(new_value: int) -> void:
	if new_value < 1:
		return
	base_max_health = new_value


func _scale_stats(new_level: int) -> void:
	health.maximum = base_max_health + (base_max_health / 4) * (new_level - 1)
	health.current = health.maximum
	damage.value = base_damage + (base_damage / 4) * (new_level - 1)


func _on_current_health_changed(new_value: int) -> void:
	if new_value == 0:
		die()


func _on_level_changed(new_level: int) -> void:
	level_changed.emit(new_level)
	_scale_stats(new_level)
	level_label.text = str(new_level)


func _update_health_bar_fill() -> void:
	if team == Team.PLAYER:
		health_bar.set_fill_to_green()
	else:
		health_bar.set_fill_to_red()
