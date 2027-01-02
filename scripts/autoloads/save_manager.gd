extends Node

const SAVE_PATH := "user://save.cfg"

var health := 5
var max_health := 5
var possession := 0.0
var player_position := Vector3.ZERO

func _ready() -> void:
	load_game()

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "health", health)
	config.set_value("player", "max_health", max_health)
	config.set_value("player", "possession", possession)
	config.set_value("player", "position_x", player_position.x)
	config.set_value("player", "position_y", player_position.y)
	config.set_value("player", "position_z", player_position.z)
	config.save(SAVE_PATH)

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	health = config.get_value("player", "health", 5)
	max_health = config.get_value("player", "max_health", 5)
	possession = config.get_value("player", "possession", 0.0)
	var x = config.get_value("player", "position_x", 0.0)
	var y = config.get_value("player", "position_y", 0.0)
	var z = config.get_value("player", "position_z", 0.0)
	player_position = Vector3(x, y, z)

func update_from_player(player: Node) -> void:
	if player == null:
		return
	health = player.get("health")
	max_health = player.get("max_health")
	possession = player.get("possession")
	player_position = player.global_position
	save_game()
