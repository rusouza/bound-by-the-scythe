extends Node
class_name PlayerMovement

const SPEED := 3.2
const JUMP_VELOCITY := 6.5
const MOUSE_SENSITIVITY := 0.0022
const PITCH_MIN := deg_to_rad(-40.0)
const PITCH_MAX := deg_to_rad(-6.0)
const PITCH_REST := deg_to_rad(-24.0)
const YAW_FOLLOW := 2.8
const YAW_FOLLOW_SLOW := 1.4
const YAW_FOLLOW_FAST := 7.0
const PITCH_FOLLOW := 1.6
const LOOK_HOLD := 0.45
const TURN_RATE := 12.0

var _yaw := 0.0
var _pitch := PITCH_REST
var _look_hold := 0.0

@onready var _pivot: Node3D
@onready var _arm: SpringArm3D

func setup(pivot: Node3D, arm: SpringArm3D) -> void:
	_pivot = pivot
	_arm = arm
	_arm.add_excluded_object(get_parent().get_rid())
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func get_input_direction() -> Vector3:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (_pivot.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	return direction

func update_camera(delta: float) -> void:
	# Camera follow logic goes here
	pass
