@abstract class_name ProjectileListener
extends Node

var projectile: Projectile


func connect_to_projectile(projectile: Projectile) -> void:
	self.projectile = projectile
	projectile.add_child(self)
	start_listening(projectile)


@abstract func start_listening(projectile: Projectile) -> void
