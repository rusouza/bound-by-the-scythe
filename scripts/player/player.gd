extends CharacterBody3D

@onready var movement: PlayerMovement = $Movement
@onready var combat: PlayerCombat = $Combat
@onready var animation: PlayerAnimation = $Animation
@onready var scythe: PlayerScythe = $Scythe
@onready var model: Node3D = $Model
@onready var skeleton: Skeleton3D = $Model/Skeleton3D
@onready var anim: AnimationPlayer = $Model/AnimationPlayer
@onready var pivot: Node3D = $CameraPivot
@onready var arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var weapon: Node3D = $Model/Skeleton3D/RightHand/Weapon
@onready var hit: ShapeCast3D = $Model/Skeleton3D/RightHand/Weapon/HitCast
@onready var whoosh: AudioStreamPlayer3D = $Whoosh

var max_health := 5
var health := 5
var possession := 0.0

func _ready() -> void:
	movement.setup(pivot, arm, model)
	combat.setup(hit, whoosh)
	animation.setup(skeleton, anim)
	scythe.setup(weapon, skeleton, anim)
	scythe.seat()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	movement.handle_unhandled_input(event)
	if event.is_action_pressed("attack"):
		combat.request_attack()
	if event.is_action_pressed("dodge"):
		combat.request_dodge()

func _physics_process(delta: float) -> void:
	combat.update(delta)
	movement.update_camera(delta)
	var direction := movement.get_move_direction()
	if direction:
		velocity.x = direction.x * movement.SPEED
		velocity.z = direction.z * movement.SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, movement.SPEED)
		velocity.z = move_toward(velocity.z, 0, movement.SPEED)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
