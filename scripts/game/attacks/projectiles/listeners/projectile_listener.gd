@abstract class_name ProjectileListener
extends Node

var projectile: Projectile


func connect_to_projectile(proj: Projectile) -> void:
	self.projectile = proj
	proj.add_child(self)
	start_listening(proj)


@abstract func start_listening(proj: Projectile) -> void
