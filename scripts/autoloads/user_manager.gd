# UserManager autoload
extends Node

var user_config_file_path: String = "user://user_config.cfg"
var user_config_file_password: String = "1hJ'@E8iC-X8Gi</iCe6D`_f"
var user_data: UserData


func _ready() -> void:
	load_user_data()


func save_user_data() -> void:
	if not user_data:
		create_new_user()
	var config := ConfigFile.new()
	var hs_section: String = "Highscores"
	config.set_value(hs_section, "highscores", user_data.highscores)
	var err = config.save_encrypted_pass(user_config_file_path, user_config_file_password)
	if err == OK:
		print("Saved user data successfully.")
	else:
		print("Failed to save user data.")


func load_user_data() -> void:
	var config := ConfigFile.new()
	var err = config.load_encrypted_pass("user://user_config.cfg", user_config_file_password)
	if err != OK:
		print("User config file failed to load.")
		create_new_user()
		return
	var user_data := UserData.new()
	var success: bool = true
	var sections: PackedStringArray = config.get_sections()
	var hs_section: String = "Highscores"
	if hs_section not in sections:
		print("User data is missing %s section." % hs_section)
		success = false
	else:
		var highscores = config.get_value(hs_section, "highscores", {})
		if highscores == null or highscores is not Dictionary[GameDifficulty, int]:
			print("User data highscores are invalid.")
			success = false
		else:
			user_data.highscores = highscores
	
	if not success:
		print("User data load not successful - creating new user.")
		create_new_user()
	else:
		self.user_data = user_data
		print("All user data loaded successfully.")


func create_new_user() -> void:
	print("Creating new user data...")
	user_data = UserData.new()
	var highscores: Dictionary[GameDifficulty, int] = {}
	for diff: GameDifficulty in Game.difficulties:
		highscores[diff] = 0
	user_data.highscores = highscores
	save_user_data()


func save_kill_count(diff: GameDifficulty, count: int) -> void:
	if not user_data:
		return
	if not user_data.highscores:
		return
	if user_data.highscores[diff] >= count:
		return
	user_data.highscores[diff] = count
	save_user_data()
