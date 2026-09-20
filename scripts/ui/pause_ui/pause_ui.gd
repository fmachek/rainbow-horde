class_name PauseUI
extends Control

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton
@onready var exit_button: Button = %ExitButton


func _ready() -> void:
	SignalBus.paused_game.connect(show)
	SignalBus.resumed_game.connect(hide)
	resume_button.pressed.connect(SignalBus.pressed_resume.emit)
	restart_button.pressed.connect(SignalBus.pressed_restart.emit)
	menu_button.pressed.connect(SignalBus.pressed_menu_button.emit)
	exit_button.pressed.connect(SignalBus.pressed_exit_game.emit)
