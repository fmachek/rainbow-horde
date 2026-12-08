# SignalBus autoload
# Used to connect different distant parts of the game (for example UI
# and in-game objects). Something emits one of the signals listed here and
# something else catches it.
extends Node

#region game essentials
signal paused_game()
signal resumed_game()
signal pressed_start_game(selected_difficulty: GameDifficulty)
signal pressed_play()
signal pressed_exit_game()
signal pressed_pause()
signal pressed_resume()
signal pressed_restart()
signal pressed_menu_button()
#endregion

#region characters
signal character_died(character: Character)
signal character_took_damage(amount: int, is_crit: bool, character: Character)
#endregion

#region player

#region level and xp
signal player_level_changed(new_level: int)
signal player_current_xp_changed(new_xp: int)
signal player_required_xp_changed(new_required_xp: int)
signal player_gained_xp(amount: int)
#endregion

signal player_character_ready(player_character: PlayerCharacter)
signal player_died()
signal player_healed(amount: int, player: PlayerCharacter)
signal player_equipped_weapon(weapon: Weapon)
signal player_dropped_weapon(weapon: Weapon)

#endregion

#region kill count and rewards

#region logic
signal kill_count_changed(new_kill_count: int)
signal rewards_waiting_changed(new_amount: int)
signal generated_reward_options(options: Array[Reward])
signal unlocked_weapon(weapon: Weapon)
#endregion

#region UI
signal reward_ui_accepted()
signal selected_reward(reward: Reward, is_fallback: bool)
#endregion

#endregion

#region in-game stuff
signal area_configuration_generated(area_configuration: Array[ColorArea])
signal time_until_color_area_swap_changed(new_time: float)
signal weapon_pick_up_pressed(weapon: Weapon)
signal projectile_spawned(projectile: Projectile)
signal rush_started(duration: float)
signal rush_ended()
#endregion

#region misc UI stuff
signal death_fade_in_finished()
#endregion

#region weapon salvaging
signal pressed_salvage_weapon(weapon: Weapon)
signal salvaged_weapon(weapon: Weapon)
#endregion


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
