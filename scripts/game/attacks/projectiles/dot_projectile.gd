class_name DoTProjectile
extends Projectile

@export var dot_scene: PackedScene
@export var overrides_dot_variables: bool = false

var damage_per_tick: int = 1
var tick_amount: int = 1
var time_per_tick: float = 1


func _ready() -> void:
	super()
	hit_character.connect(apply_dot)
	hit_tile_map.connect(explode.unbind(1))
	var rand: int = randi_range(0, 1)
	if rand == 1:
		$Sprite2D.flip_v = true


func apply_dot(character: Character) -> void:
	var dot: DamageOverTimeEffect = dot_scene.instantiate()
	dot.damage_multiplier = self.damage_multiplier
	dot.attack_color = attack_color
	if overrides_dot_variables:
		dot.damage_per_tick = damage_per_tick
		dot.time_per_tick = time_per_tick
		dot.total_ticks = tick_amount
	character.apply_dot(dot)
