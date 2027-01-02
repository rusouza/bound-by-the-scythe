extends Node

## Simple save system using ConfigFile.
## Saves health, possession and player position.

const SAVE_PATH := "user://save.cfg"

var config := ConfigFile.new()

func _ready() -> void:
	load_game()

func save_game(player: Node) -> void:
	if not is_instance_valid(player):
		return
	config.set_value("player", "health", player.get("health"))
	config.set_value("player", "max_health", player.get("max_health"))
	config.set_value("player", "possession", player.get("possession"))
	if player is Node3D:
		config.set_value("player", "position", (player as Node3D).global_position)
	config.save(SAVE_PATH)

func load_game() -> Dictionary:
	var data := {}
	if config.load(SAVE_PATH) != OK:
		return data
	data["health"] = config.get_value("player", "health", 5)
	data["max_health"] = config.get_value("player", "max_health", 5)
	data["possession"] = config.get_value("player", "possession", 0.0)
	data["position"] = config.get_value("player", "position", Vector3.ZERO)
	return data

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
