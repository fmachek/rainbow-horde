class_name BasicProjectile
extends Projectile
## Represents a type of [Projectile] which deals damage to [Character]s on hit and
## explodes upon hitting a [TileMapLayer].


func _ready() -> void:
	super()
	hit_character.connect(deal_damage)
	hit_tile_map.connect(explode.unbind(1))
