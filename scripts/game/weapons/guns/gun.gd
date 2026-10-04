class_name Gun
extends Weapon

signal fired_projectile(projectile: Projectile)

@export var gun_data: GunData
@export var projectile_scene: PackedScene

var projectile_speed: float
var projectile_amount: int
var projectile_spread: float
var pierce: int

@onready var muzzle: Node2D = body.get_node("Muzzle")


func _ready() -> void:
	super()
	projectile_speed = gun_data.projectile_speed
	projectile_amount = gun_data.projectile_amount
	projectile_spread = gun_data.projectile_spread
	pierce = gun_data.pierce


func _perform_action() -> void:
	fire_projectile_cone(
			projectile_amount,
			deg_to_rad(projectile_spread),
			aim_direction
	)


func fire_projectile(direction: Vector2) -> Projectile:
	var projectile: Projectile = projectile_scene.instantiate()
	projectile.team = team
	projectile.attack_color = attack_color
	projectile.damage = base_damage
	var holder_damage: int = holder.damage.value
	projectile.damage_multiplier = (float(holder_damage) / 100.0)
	projectile.crit_chance = crit_chance
	projectile.max_collisions = pierce + 1
	projectile.speed = projectile_speed
	projectile.direction = direction
	projectile.global_position = muzzle.global_position
	fired_projectile.emit(projectile)
	SignalBus.projectile_spawned.emit(projectile)
	return projectile


func fire_projectile_cone(amount: int, spread_angle: float, direction: Vector2) -> Array[Projectile]:
	if amount <= 0:
		return []
	if amount == 1:
		var projectile: Projectile = fire_projectile(direction)
		return [projectile]
	var center_angle: float = direction.angle()
	var start_angle: float = center_angle - spread_angle / 2
	var projectiles: Array[Projectile] = []
	for i in range(amount):
		var angle: float = start_angle + (spread_angle / (amount - 1)) * i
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
