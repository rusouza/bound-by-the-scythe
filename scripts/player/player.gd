extends CharacterBody3D

const SPEED := 3.2
const JUMP_VELOCITY := 6.5
const MOUSE_SENSITIVITY := 0.0025
const PITCH_MIN := deg_to_rad(-55.0)
const PITCH_MAX := deg_to_rad(30.0)
const TURN_RATE := 12.0

@onready var _model: Node3D = $Model
@onready var _skeleton: Skeleton3D = $Model/Skeleton3D
@onready var _mesh: MeshInstance3D = $Model/Skeleton3D/Cube_001
@onready var _anim: AnimationPlayer = $Model/AnimationPlayer
@onready var _pivot: Node3D = $CameraPivot
@onready var _arm: SpringArm3D = $CameraPivot/SpringArm3D

var _yaw := 0.0
var _pitch := -0.18
var health := 5
var _stun := 0.0


func _ready() -> void:
	_bind_skin()
	_prepare_library()
	_install_clip("walk", "res://assets/models/X Bot@Walking.fbx")
	_install_clip("idle", "res://assets/models/X Bot@Standing Idle.fbx")
	_anim.play("idle")
	_model.rotation.y = PI
	_arm.add_excluded_object(get_rid())
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _bind_skin() -> void:
	var source := _mesh.skin
	if source == null:
		return
	var skin := source.duplicate() as Skin
	for index in skin.get_bind_count():
		var bone := _skeleton.find_bone(skin.get_bind_name(index))
		if bone >= 0:
			skin.set_bind_bone(index, bone)
	_mesh.skin = skin


func _prepare_library() -> void:
	var source := _anim.get_animation_library("")
	var library := AnimationLibrary.new()
	if source != null:
		for anim_name in source.get_animation_list():
			library.add_animation(anim_name, source.get_animation(anim_name))
	if _anim.has_animation_library(""):
		_anim.remove_animation_library("")
	_anim.add_animation_library("", library)


## Walking and idle were authored on the shorter X Bot. Keep that rotation
## and scale only the hips height onto this skeleton so the feet stay planted.
func _install_clip(clip_name: String, scene_path: String) -> void:
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("Missing animation scene: %s" % scene_path)
		return
	var donor := packed.instantiate()
	var donor_player := donor.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if donor_player == null or not donor_player.has_animation("mixamo_com"):
		donor.free()
		push_error("No mixamo_com clip in %s" % scene_path)
		return
	var clip := donor_player.get_animation("mixamo_com").duplicate() as Animation
	donor.free()
	clip.loop_mode = Animation.LOOP_LINEAR
	_plant_hips(clip)
	var library := _anim.get_animation_library("")
	if library.has_animation(clip_name):
		library.remove_animation(clip_name)
	library.add_animation(clip_name, clip)


func _plant_hips(clip: Animation) -> void:
	var hips := _skeleton.find_bone("mixamorig_Hips")
	if hips < 0:
		return
	var rest := _skeleton.get_bone_global_rest(hips).origin
	for track in clip.get_track_count():
		if String(clip.track_get_path(track)) != "Skeleton3D:mixamorig_Hips":
			continue
		if clip.track_get_type(track) != Animation.TYPE_POSITION_3D:
			continue
		if clip.track_get_key_count(track) == 0:
			continue
		var first := clip.track_get_key_value(track, 0) as Vector3
		var scale_y := rest.y / first.y if absf(first.y) > 0.001 else 1.0
		for key in clip.track_get_key_count(track):
			var value := clip.track_get_key_value(track, key) as Vector3
			clip.track_set_key_value(track, key, Vector3(rest.x, value.y * scale_y, rest.z))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * MOUSE_SENSITIVITY
		_pitch = clampf(_pitch - event.relative.y * MOUSE_SENSITIVITY, PITCH_MIN, PITCH_MAX)


func _process(_delta: float) -> void:
	_pivot.rotation = Vector3(_pitch, _yaw, 0.0)


func is_alive() -> bool:
	return health > 0


func take_damage(amount: int, knockback: Vector3 = Vector3.ZERO) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	_stun = 0.35
	velocity.x = knockback.x
	velocity.z = knockback.z
	if knockback.y > velocity.y:
		velocity.y = knockback.y
	if health == 0:
		velocity.x = 0.0
		velocity.z = 0.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	if health <= 0 or _stun > 0.0:
		_stun = maxf(_stun - delta, 0.0)
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		move_and_slide()
		if _anim.has_animation("idle") and _anim.current_animation != "idle":
			_anim.play("idle")
		return

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := _pivot.global_basis * Vector3(input.x, 0.0, input.y)
	direction.y = 0.0
	if direction.length_squared() > 0.0001:
		direction = direction.normalized()
	else:
		direction = Vector3.ZERO

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	move_and_slide()

	if direction != Vector3.ZERO:
		var facing := Basis.looking_at(direction, Vector3.UP, true)
		_model.basis = _model.basis.slerp(facing, 1.0 - exp(-TURN_RATE * delta))

	var clip := "walk" if direction != Vector3.ZERO and is_on_floor() else "idle"
	if _anim.has_animation(clip) and _anim.current_animation != clip:
		_anim.play(clip)
