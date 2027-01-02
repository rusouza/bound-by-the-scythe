extends Control

const ARENA := "res://scenes/levels/physics_blockout.tscn"

@onready var _new_game: Button = $Center/Column/NewGame


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	preload("res://scripts/ui/menu_chrome.gd").apply(self)
	_new_game.pressed.connect(_start)
	$Center/Column/Quit.pressed.connect(_quit)
	_new_game.grab_focus()


func _start() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(ARENA)


func _quit() -> void:
	get_tree().quit()
