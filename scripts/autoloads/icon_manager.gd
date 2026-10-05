# IconManager autoload
extends Node


func _ready() -> void:
	var img = load("res://assets/icons/icon.png").get_image()
	img.resize(48, 48, Image.INTERPOLATE_LANCZOS)
	DisplayServer.set_icon(img)
