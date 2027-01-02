extends CanvasLayer

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const ARENA := "res://scenes/levels/physics_blockout.tscn"

@onready var _root: Control = $Root
@onready var _resume: Button = $Root/Center/Column/Resume


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	preload("res://scripts/ui/menu_chrome.gd").apply(_root)
	_root.visible = false
	_resume.pressed.connect(_resume_game)
	$Root/Center/Column/NewGame.pressed.connect(_new_game)
	$Root/Center/Column/MainMenu.pressed.connect(_main_menu)


func _input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("pause"):
		return
	if get_tree().paused:
		_resume_game()
	else:
		_open()
	get_viewport().set_input_as_handled()


func _open() -> void:
	_root.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_resume.grab_focus()


func _resume_game() -> void:
	_root.visible = false
	_resume.release_focus()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _soldier_alive() else Input.MOUSE_MODE_VISIBLE


func _new_game() -> void:
	_leave(ARENA)


func _main_menu() -> void:
	_leave(MAIN_MENU)


func _leave(scene_path: String) -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(scene_path)


func _soldier_alive() -> bool:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_method("is_alive"):
		return false
	return bool(player.call("is_alive"))
