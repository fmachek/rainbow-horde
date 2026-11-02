class_name DamageLabel
extends Label

const PLAYER_DMG_TAKEN_COLOR: Color = Color(0.95, 0.0, 0.0, 1.0)
const ENEMY_DMG_TAKEN_COLOR: Color = Color(1.0, 1.0, 1.0, 1.0)
const HEAL_COLOR: Color = Color(0.0, 1.0, 0.0, 1.0)
const Y_MOVEMENT: float = -30.0
const TWEEN_TIME: float = 1.0

var _pos_tween: Tween
var _alpha_tween: Tween


func _ready() -> void:
	_play_tween()


func display_damage_taken(amount: int, is_crit: bool, character: Character) -> void:
	if character.team == Character.Team.PLAYER:
		display_player_damage_taken(amount, is_crit)
	else:
		display_enemy_damage_taken(amount, is_crit)


func display_heal(amount: int) -> void:
	set_damage_text(amount, false)
	add_theme_color_override("font_color", HEAL_COLOR)


func display_player_damage_taken(amount: int, is_crit: bool) -> void:
	set_damage_text(amount, is_crit)
	add_theme_color_override("font_color", PLAYER_DMG_TAKEN_COLOR)


func display_enemy_damage_taken(amount: int, is_crit: bool) -> void:
	set_damage_text(amount, is_crit)
	add_theme_color_override("font_color", ENEMY_DMG_TAKEN_COLOR)


func set_damage_text(amount: int, is_crit: bool) -> void:
	text = str(amount)
	if is_crit:
		text += "!"


func _play_tween() -> void:
	_play_alpha_tween()
	_play_pos_tween()


func _play_pos_tween() -> void:
	if _pos_tween:
		_pos_tween.kill()
	_pos_tween = create_tween()
	var final_pos: Vector2 = global_position + Vector2(0, Y_MOVEMENT)
	_pos_tween.tween_property(self, "global_position", final_pos, TWEEN_TIME)


func _play_alpha_tween() -> void:
	if _alpha_tween:
		_alpha_tween.kill()
	_alpha_tween = create_tween()
	var final_alpha: float = 0.0
	_alpha_tween.tween_property(self, "modulate:a", final_alpha, TWEEN_TIME)
	_alpha_tween.tween_callback(queue_free)
