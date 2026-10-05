class_name BasicProjectile
extends Projectile


func _ready() -> void:
	super()
	hit_character.connect(deal_damage)
	hit_tile_map.connect(explode.unbind(1))
