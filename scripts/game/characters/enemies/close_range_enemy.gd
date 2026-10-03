class_name CloseRangeEnemy
extends Enemy

signal damage_range_changed(new_range: float)
signal damage_tick_changed(new_tick: float)
signal started_damaging()
signal stopped_damaging()

@export var damage_range: float = 28.0: set = set_damage_range
@export var damage_tick: float = 0.2: set = set_damage_tick
@export var base_attack_damage: int = 20

var _is_damaging: bool = false: set = _set_is_damaging

@onready var damage_area: Area2D = get_node("DamageArea")
@onready var damage_tick_timer: Timer = get_node("DamageTickTimer")


func _ready() -> void:
	super()
	damage_range_changed.connect(_update_damage_area_radius)
	damage_tick_changed.connect(_update_damage_wait_time)
	started_damaging.connect(_on_started_damaging)
	stopped_damaging.connect(damage_tick_timer.stop)
	_update_damage_area_radius(damage_range)
	_update_damage_wait_time(damage_tick)


func deal_damage() -> void:
	if not _is_damaging:
		return
	var bodies: Array[Node2D] = damage_area.get_overlapping_bodies()
	var enemies_in_range: int = 0
	for body: Node2D in bodies:
		if body is Character:
			if body.team != team:
				var attack_damage: int = float(base_attack_damage) * \
						(float(damage.value) / 100.0)
				body.take_damage(attack_damage, crit_chance.value)
				enemies_in_range += 1
	if enemies_in_range == 0:
		_is_damaging = false


func set_damage_range(new_value: float) -> void:
	if damage_range == new_value:
		return
	damage_range = new_value
	damage_range_changed.emit(new_value)


func set_damage_tick(new_tick: float) -> void:
	if damage_tick == new_tick:
		return
	damage_tick = new_tick
	damage_tick_changed.emit(new_tick)


func _set_is_damaging(new_value: bool) -> void:
	if _is_damaging == new_value:
		return
	_is_damaging = new_value
	if _is_damaging:
		started_damaging.emit()
	else:
		stopped_damaging.emit()


func _on_damage_area_body_entered(body: Node2D) -> void:
	if body is not Character:
		return
	var character: Character = body
	if character.team == team:
		return
	if damage_tick_timer.is_stopped():
		# Enemy found => start damaging
		_is_damaging = true
	else:
		await damage_tick_timer.timeout
		_is_damaging = true


func _on_started_damaging() -> void:
	deal_damage()
	damage_tick_timer.start()


func _update_damage_area_radius(new_radius: float) -> void:
	var col_shape: CollisionShape2D = damage_area.get_node("CollisionShape2D")
	var new_shape := CircleShape2D.new()
	new_shape.radius = new_radius
	col_shape.shape = new_shape


# This method could use improvements
func _update_damage_wait_time(new_time: float) -> void:
	if not is_instance_valid(damage_tick_timer):
		return
	damage_tick_timer.stop()
	damage_tick_timer.wait_time = new_time
	if _is_damaging:
		damage_tick_timer.start()
