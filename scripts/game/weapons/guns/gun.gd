class_name Gun
extends Weapon

signal fired_projectile(projectile: Projectile)
signal current_ammo_changed(new_ammo: int)
signal max_ammo_changed(new_ammo: int)

@export var projectile_scene: PackedScene

var projectile_speed: float
var projectile_amount: int
var projectile_spread: float
var pierce: int
var max_ammo: int: set = set_max_ammo
var current_ammo: int: set = set_current_ammo
var reload_time: float

var is_reloading: bool = false

@onready var muzzle: Node2D = body.get_node("Muzzle")
@onready var ammo_label: Label = %AmmoLabel


func _ready() -> void:
	super()
	if weapon_data is not GunData:
		return
	projectile_speed = weapon_data.projectile_speed
	projectile_amount = weapon_data.projectile_amount
	projectile_spread = weapon_data.projectile_spread
	pierce = weapon_data.pierce
	reload_time = weapon_data.reload_time
	max_ammo = weapon_data.max_ammo
	if max_ammo % projectile_amount != 0:
		max_ammo -= max_ammo % projectile_amount
	current_ammo = max_ammo
	if max_ammo > 0 and reload_time > 0.0:
		max_ammo_changed.connect(_update_ammo_label.unbind(1))
		current_ammo_changed.connect(_update_ammo_label.unbind(1))
		_update_ammo_label()
		ammo_label.show()


func _perform_action() -> void:
	fire_projectile_cone(
			projectile_amount,
			deg_to_rad(projectile_spread),
			aim_direction
	)


func start_cooldown() -> void:
	if max_ammo > 0 and reload_time > 0.0:
		if current_ammo == 0:
			start_reloading()
			return
	super.start_cooldown()


func start_reloading() -> void:
	if is_reloading or current_ammo == max_ammo:
		return
	is_on_cooldown = true
	is_reloading = true
	if not cooldown_timer.is_stopped():
		cooldown_timer.stop()
	cooldown_ended.connect(reload)
	cooldown_started.emit(reload_time)


func reload() -> void:
	is_reloading = false
	current_ammo = max_ammo
	if cooldown_ended.is_connected(reload):
		cooldown_ended.disconnect(reload)


func fire_projectile(direction: Vector2) -> Projectile:
	var projectile: Projectile = projectile_scene.instantiate()
	projectile.team = team
	projectile.attack_color = attack_color
	var bonus_color_damage: int = get_current_color_bonus_damage()
	projectile.damage = base_damage + bonus_color_damage
	var holder_damage: int = holder.damage.value
	projectile.damage_multiplier = (float(holder_damage) / 100.0)
	projectile.crit_chance = crit_chance
	projectile.max_collisions = pierce + 1
	projectile.speed = projectile_speed
	projectile.direction = direction
	projectile.global_position = muzzle.global_position
	fired_projectile.emit(projectile)
	SignalBus.projectile_spawned.emit(projectile)
	if max_ammo > 0:
		current_ammo -= 1
	return projectile


func fire_projectile_cone(amount: int, spread_angle: float, direction: Vector2) -> Array[Projectile]:
	var actual_amount: int
	if max_ammo > 0:
		if current_ammo >= amount:
			actual_amount = amount
		else:
			actual_amount = current_ammo
		if actual_amount <= 0:
			return []
	else:
		actual_amount = amount
	if actual_amount == 1:
		var projectile: Projectile = fire_projectile(direction)
		return [projectile]
	var center_angle: float = direction.angle()
	var start_angle: float = center_angle - spread_angle / 2
	var projectiles: Array[Projectile] = []
	for i in range(actual_amount):
		var angle: float = start_angle + (spread_angle / (actual_amount - 1)) * i
		var dir: Vector2 = Vector2.from_angle(angle)
		var projectile: Projectile = fire_projectile(dir)
		projectiles.append(projectile)
	return projectiles


func fire_inaccurate_projectile(inaccuracy_spread: float, direction: Vector2) -> Projectile:
	var random_angle: float = randf_range(
		-inaccuracy_spread / 2,
		inaccuracy_spread / 2
	)
	var proj_direction: Vector2 = direction.rotated(deg_to_rad(random_angle))
	return fire_projectile(proj_direction)


func set_current_ammo(new_value: int) -> void:
	if new_value < 0 or new_value > max_ammo:
		return
	if current_ammo == new_value:
		return
	current_ammo = new_value
	current_ammo_changed.emit(new_value)


func set_max_ammo(new_value: int) -> void:
	if new_value < 0:
		return
	if max_ammo == new_value:
		return
	max_ammo = new_value
	current_ammo_changed.emit(new_value)
	if current_ammo > max_ammo:
		current_ammo = max_ammo


func _update_ammo_label() -> void:
	ammo_label.text = "%d/%d" % [current_ammo, max_ammo]
