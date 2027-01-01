extends CharacterBody3D

const SPEED := 3.2
const JUMP_VELOCITY := 6.5
const MOUSE_SENSITIVITY := 0.0025
const PITCH_MIN := deg_to_rad(-55.0)
const PITCH_MAX := deg_to_rad(30.0)
const TURN_RATE := 12.0
const ATTACK_LENGTH := 1.05
const WINDUP_END := 0.32
const ACTIVE_END := 0.62
const ATTACK_BUFFER := 0.18
const ATTACK_DAMAGE := 1
const HITSTOP := 0.06
const SCYTHE_SCALE := 0.72
const GRIP_LOCAL := Vector3(0.0, 0.46, 0.0)
## BoneAttachment sits on the wrist. Slide the leather into the palm.
const PALM_LOCAL := Vector3(0.0, 0.09, 0.0)

@onready var _model: Node3D = $Model
@onready var _skeleton: Skeleton3D = $Model/Skeleton3D
@onready var _mesh: MeshInstance3D = $Model/Skeleton3D/Cube_001
@onready var _anim: AnimationPlayer = $Model/AnimationPlayer
@onready var _pivot: Node3D = $CameraPivot
@onready var _arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var _weapon: Node3D = $Model/Skeleton3D/RightHand/Weapon
@onready var _hit: ShapeCast3D = $Model/Skeleton3D/RightHand/Weapon/HitCast
@onready var _whoosh: AudioStreamPlayer3D = $Whoosh

var attack_requested := false
var _yaw := 0.0
var _pitch := -0.18
var health := 5
var _stun := 0.0
var _attack_buffer := 0.0
var _attack_time := 0.0
var _hitstop := 0.0
var _window_open := false
var _whoosh_played := false
var _attacking_prev := false
var _hit_ids: Dictionary = {}
var _tree: AnimationTree

func _ready() -> void:
	_bind_skin()
	_prepare_library()
	_install_clip("walk", "res://assets/models/X Bot@Walking.fbx")
	_install_clip("idle", "res://assets/models/X Bot@Standing Idle.fbx")
	_apply_carry()
	_install_attack()
	_seat_scythe()
	_build_tree()
	_hit.enabled = false
	_hit.target_position = Vector3.ZERO
	_hit.add_exception($Hurtbox)
	_whoosh.stream = _make_whoosh()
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


## One heavy arc. The body holds the idle stance. The right arm cocks
## back, sweeps the blade through the front, then recovers.
func _install_attack() -> void:
	var library := _anim.get_animation_library("")
	var idle := library.get_animation("idle")
	var attack := Animation.new()
	attack.length = ATTACK_LENGTH
	attack.loop_mode = Animation.LOOP_NONE
	var arm_path := NodePath("Skeleton3D:mixamorig_RightArm")
	var fore_path := NodePath("Skeleton3D:mixamorig_RightForeArm")
	var hand_path := NodePath("Skeleton3D:mixamorig_RightHand")
	var arm_idle := Quaternion.IDENTITY
	var fore_idle := Quaternion.IDENTITY
	var hand_idle := Quaternion.IDENTITY
	for track in idle.get_track_count():
		if idle.track_get_key_count(track) == 0:
			continue
		var path := idle.track_get_path(track)
		var value: Variant = idle.track_get_key_value(track, 0)
		if path == arm_path and idle.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			arm_idle = value as Quaternion
			continue
		if path == fore_path and idle.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			fore_idle = value as Quaternion
			continue
		if path == hand_path and idle.track_get_type(track) == Animation.TYPE_ROTATION_3D:
			hand_idle = value as Quaternion
			continue
		var copied := attack.add_track(idle.track_get_type(track))
		attack.track_set_path(copied, path)
		attack.track_set_interpolation_type(copied, Animation.INTERPOLATION_LINEAR)
		attack.track_insert_key(copied, 0.0, value)
		attack.track_insert_key(copied, ATTACK_LENGTH, value)
	var arm_track := attack.add_track(Animation.TYPE_ROTATION_3D)
	attack.track_set_path(arm_track, arm_path)
	attack.track_set_interpolation_type(arm_track, Animation.INTERPOLATION_LINEAR)
	attack.track_insert_key(arm_track, 0.0, arm_idle)
	attack.track_insert_key(arm_track, WINDUP_END, arm_idle * _arm_extra(12.0, 40.0))
	attack.track_insert_key(arm_track, 0.5, arm_idle * _arm_extra(-18.0, -12.0))
	attack.track_insert_key(arm_track, ATTACK_LENGTH, arm_idle)
	var fore_track := attack.add_track(Animation.TYPE_ROTATION_3D)
	attack.track_set_path(fore_track, fore_path)
	attack.track_set_interpolation_type(fore_track, Animation.INTERPOLATION_LINEAR)
	attack.track_insert_key(fore_track, 0.0, fore_idle)
	attack.track_insert_key(fore_track, WINDUP_END, fore_idle * Quaternion(Vector3(1, 0, 0), deg_to_rad(20.0)))
	attack.track_insert_key(fore_track, 0.5, fore_idle * Quaternion(Vector3(1, 0, 0), deg_to_rad(-55.0)))
	attack.track_insert_key(fore_track, ATTACK_LENGTH, fore_idle)
	var hand_track := attack.add_track(Animation.TYPE_ROTATION_3D)
	attack.track_set_path(hand_track, hand_path)
	attack.track_set_interpolation_type(hand_track, Animation.INTERPOLATION_LINEAR)
	var blade_around := Quaternion(Vector3(0, 1, 0), deg_to_rad(140.0))
	attack.track_insert_key(hand_track, 0.0, hand_idle)
	attack.track_insert_key(hand_track, WINDUP_END, hand_idle * Quaternion(Vector3(0, 1, 0), deg_to_rad(35.0)))
	attack.track_insert_key(hand_track, 0.5, hand_idle * blade_around)
	attack.track_insert_key(hand_track, ATTACK_LENGTH, hand_idle)
	if library.has_animation("attack"):
		library.remove_animation("attack")
	library.add_animation("attack", attack)


func _arm_extra(z_degrees: float, x_degrees: float) -> Quaternion:
	return Quaternion(Vector3(0, 0, 1), deg_to_rad(z_degrees)) * Quaternion(Vector3(1, 0, 0), deg_to_rad(x_degrees))


## Close the fingers around the leather. The thumb and the arm stay on the
## Mixamo idle so the scythe rests at the side.
func _apply_carry() -> void:
	var library := _anim.get_animation_library("")
	var idle := library.get_animation("idle")
	var curl := Quaternion(Vector3(1, 0, 0), deg_to_rad(36.0))
	var arm := _bone_rotation(idle, "mixamorig_RightArm")
	var fore := _bone_rotation(idle, "mixamorig_RightForeArm")
	for clip_name in ["idle", "walk"]:
		var clip := library.get_animation(clip_name)
		for bone_name in _right_fingers():
			if _skeleton.find_bone(bone_name) < 0:
				continue
			_lock_bone_rotation(clip, bone_name, _bone_rotation(idle, bone_name) * curl)
	var walk := library.get_animation("walk")
	_lock_bone_rotation(walk, "mixamorig_RightArm", arm)
	_lock_bone_rotation(walk, "mixamorig_RightForeArm", fore)


func _right_fingers() -> Array[String]:
	var names: Array[String] = []
	for finger in ["Index", "Middle", "Ring", "Pinky"]:
		for joint in [1, 2, 3]:
			names.append("mixamorig_RightHand%s%d" % [finger, joint])
	return names


func _bone_rotation(clip: Animation, bone_name: String) -> Quaternion:
	var path := "Skeleton3D:" + bone_name
	for track in clip.get_track_count():
		if String(clip.track_get_path(track)) != path:
			continue
		if clip.track_get_type(track) != Animation.TYPE_ROTATION_3D or clip.track_get_key_count(track) == 0:
			continue
		return clip.track_get_key_value(track, 0) as Quaternion
	return Quaternion.IDENTITY


func _lock_bone_rotation(clip: Animation, bone_name: String, rotation: Quaternion) -> void:
	var path := "Skeleton3D:" + bone_name
	for track in clip.get_track_count():
		if String(clip.track_get_path(track)) != path:
			continue
		if clip.track_get_type(track) != Animation.TYPE_ROTATION_3D:
			continue
		for key in clip.track_get_key_count(track):
			clip.track_set_key_value(track, key, rotation)
		return


## Shaft leans behind the shoulder. Blade +X trails back, away from the face.
func _seat_scythe() -> void:
	var idle := _anim.get_animation_library("").get_animation("idle")
	_hold_pose(idle)
	var hand := _skeleton.find_bone("mixamorig_RightHand")
	if hand < 0:
		push_error("Right hand bone is missing")
		return
	var hand_basis := _skeleton.get_bone_global_pose(hand).basis
	var shaft := Vector3(-0.18, 0.90, -0.40).normalized()
	var blade := Vector3(-0.25, 0.02, -1.0)
	blade = (blade - shaft * blade.dot(shaft)).normalized()
	var carried := Basis(blade, shaft, blade.cross(shaft)).orthonormalized()
	var rotation := hand_basis.inverse() * carried
	var origin := rotation * (GRIP_LOCAL * SCYTHE_SCALE)
	_weapon.transform = Transform3D(rotation.scaled(Vector3.ONE * SCYTHE_SCALE), PALM_LOCAL - origin)


func _hold_pose(clip: Animation) -> void:
	for track in clip.get_track_count():
		if clip.track_get_key_count(track) == 0:
			continue
		var path := String(clip.track_get_path(track))
		if not path.begins_with("Skeleton3D:"):
			continue
		var bone := _skeleton.find_bone(path.trim_prefix("Skeleton3D:"))
		if bone < 0:
			continue
		var value: Variant = clip.track_get_key_value(track, 0)
		match clip.track_get_type(track):
			Animation.TYPE_ROTATION_3D:
				_skeleton.set_bone_pose_rotation(bone, value as Quaternion)
			Animation.TYPE_POSITION_3D:
				_skeleton.set_bone_pose_position(bone, value as Vector3)
			Animation.TYPE_SCALE_3D:
				_skeleton.set_bone_pose_scale(bone, value as Vector3)
	_skeleton.force_update_all_bone_transforms()


func _build_tree() -> void:
	var locomotion := AnimationNodeBlendSpace1D.new()
	locomotion.min_space = 0.0
	locomotion.max_space = 1.0
	var idle := AnimationNodeAnimation.new()
	idle.animation = "idle"
	var walk := AnimationNodeAnimation.new()
	walk.animation = "walk"
	locomotion.add_blend_point(idle, 0.0, -1, "idle")
	locomotion.add_blend_point(walk, 1.0, -1, "walk")

	var attack_anim := AnimationNodeAnimation.new()
	attack_anim.animation = "attack"
	var time_scale := AnimationNodeTimeScale.new()
	var attack_tree := AnimationNodeBlendTree.new()
	attack_tree.add_node("AttackAnim", attack_anim)
	attack_tree.add_node("TimeScale", time_scale)
	attack_tree.connect_node("TimeScale", 0, "AttackAnim")
	attack_tree.connect_node("output", 0, "TimeScale")

	var machine := AnimationNodeStateMachine.new()
	machine.add_node("Locomotion", locomotion, Vector2(-180, 0))
	machine.add_node("Attack", attack_tree, Vector2(180, 0))
	var into := AnimationNodeStateMachineTransition.new()
	into.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
	into.advance_expression = "attack_requested"
	into.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
	machine.add_transition("Locomotion", "Attack", into)
	var back := AnimationNodeStateMachineTransition.new()
	back.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	back.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END
	machine.add_transition("Attack", "Locomotion", back)
	var start := AnimationNodeStateMachineTransition.new()
	start.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	start.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
	machine.add_transition("Start", "Locomotion", start)

	_tree = AnimationTree.new()
	_tree.name = "AnimationTree"
	add_child(_tree)
	_tree.anim_player = NodePath("../Model/AnimationPlayer")
	_tree.advance_expression_base_node = NodePath("..")
	_tree.tree_root = machine
	_tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	_tree.active = true
	var playback := _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback != null:
		playback.start("Locomotion")


func _make_whoosh() -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * 0.26)
	var data := PackedByteArray()
	data.resize(count * 2)
	for index in count:
		var t := float(index) / float(count)
		var envelope := sin(PI * t) * (1.0 - t * 0.35)
		var noise := randf() * 2.0 - 1.0
		var tone := sin(TAU * (140.0 + 260.0 * (1.0 - t)) * float(index) / float(rate))
		var sample := clampf((noise * 0.7 + tone * 0.3) * envelope * 0.85, -1.0, 1.0)
		var pcm := int(sample * 32767.0)
		data[index * 2] = pcm & 255
		data[index * 2 + 1] = (pcm >> 8) & 255
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav


func _unhandled_input(event: InputEvent) -> void:
	if health <= 0:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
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
	var arc_is_live := _window_open
	health = maxi(health - amount, 0)
	# A hit during the active frames used to cut the arc off, so the blade never landed.
	if arc_is_live and health > 0:
		return
	_stun = 0.35
	_window_open = false
	_hit.enabled = false
	velocity.x = knockback.x
	velocity.z = knockback.z
	if knockback.y > velocity.y:
		velocity.y = knockback.y
	if health == 0:
		velocity = Vector3.ZERO
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_cancel_attack()


func _physics_process(delta: float) -> void:
	if _hitstop > 0.0:
		_hitstop = maxf(_hitstop - delta, 0.0)
		if _hitstop <= 0.0 and _tree != null:
			_tree.set("parameters/Attack/TimeScale/scale", 1.0)
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta

	_update_attack_request(delta)
	var attacking := _is_attacking()
	if attacking and not _attacking_prev:
		_attack_time = 0.0
		_whoosh_played = false
		_hit_ids.clear()
		_attack_buffer = 0.0
	if attacking:
		_attack_time += delta
	elif _attacking_prev:
		_window_open = false
		_hit.enabled = false
	_attacking_prev = attacking

	if health <= 0 or _stun > 0.0:
		_stun = maxf(_stun - delta, 0.0)
		_window_open = false
		_hit.enabled = false
		_cancel_attack()
		if health <= 0:
			velocity.x = 0.0
			velocity.z = 0.0
			_model.rotation.x = -1.2
		else:
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		move_and_slide()
		_tree.set("parameters/Locomotion/blend_position", 0.0)
		return

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := _pivot.global_basis * Vector3(input.x, 0.0, input.y)
	direction.y = 0.0
	if direction.length_squared() > 0.0001:
		direction = direction.normalized()
	else:
		direction = Vector3.ZERO

	if attacking:
		velocity.x = 0.0
		velocity.z = 0.0
		if _attack_time < WINDUP_END:
			_turn_toward_threat(delta)
	else:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	move_and_slide()

	if not attacking and direction != Vector3.ZERO:
		_model.basis = _model.basis.slerp(_facing_basis(direction), 1.0 - exp(-TURN_RATE * delta))

	var moving := direction != Vector3.ZERO and is_on_floor() and not attacking
	_tree.set("parameters/Locomotion/blend_position", 1.0 if moving else 0.0)
	_update_hit_window()
	if _window_open:
		_resolve_attack_hits()


func _update_attack_request(delta: float) -> void:
	if Input.is_action_just_pressed("attack") and health > 0 and _stun <= 0.0:
		_attack_buffer = ATTACK_BUFFER
	elif not _is_attacking():
		_attack_buffer = maxf(_attack_buffer - delta, 0.0)
	attack_requested = _attack_buffer > 0.0 and not _is_attacking() and health > 0 and _stun <= 0.0
	if attack_requested:
		var playback := _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		if playback != null:
			playback.travel("Attack")


func _update_hit_window() -> void:
	var open := _is_attacking() and _attack_time >= WINDUP_END and _attack_time < ACTIVE_END
	if open and not _whoosh_played:
		_whoosh_played = true
		_whoosh.play()
	_window_open = open
	_hit.enabled = open


func _resolve_attack_hits() -> void:
	_hit.force_shapecast_update()
	for index in _hit.get_collision_count():
		var victim := _enemy_with_damage(_hit.get_collider(index))
		if victim == null:
			continue
		var id := victim.get_instance_id()
		if _hit_ids.has(id):
			continue
		_hit_ids[id] = true
		var away := victim.global_position - global_position
		away.y = 0.0
		if away.length_squared() < 0.001:
			away = -_model.global_basis.z
		else:
			away = away.normalized()
		victim.take_damage(ATTACK_DAMAGE, away * 8.0 + Vector3.UP * 1.2)
		if victim.has_method("hold_hitstop"):
			victim.hold_hitstop(HITSTOP)
		_hitstop = HITSTOP
		_tree.set("parameters/Attack/TimeScale/scale", 0.0)


## The Mixamo mesh looks along its local +Z. Spawn turns that axis to world -Z.
func _facing_basis(direction: Vector3) -> Basis:
	var forward := direction.normalized()
	var right := Vector3.UP.cross(forward)
	if right.length_squared() < 0.0001:
		return _model.basis
	right = right.normalized()
	return Basis(right, forward.cross(right), forward)


func _turn_toward_threat(delta: float) -> void:
	var threat := _nearest_enemy(2.4)
	if threat == null:
		return
	var toward := threat.global_position - global_position
	toward.y = 0.0
	if toward.length_squared() < 0.04:
		return
	_model.basis = _model.basis.slerp(_facing_basis(toward), 1.0 - exp(-6.0 * delta))


func _nearest_enemy(max_distance: float) -> Node3D:
	var best: Node3D = null
	var best_dist := max_distance * max_distance
	for node in get_tree().get_nodes_in_group("enemy"):
		if not node is Node3D:
			continue
		if node.has_method("is_alive") and not node.is_alive():
			continue
		var dist := global_position.distance_squared_to((node as Node3D).global_position)
		if dist < best_dist:
			best_dist = dist
			best = node
	return best


func _enemy_with_damage(collider: Object) -> Node3D:
	var node := collider as Node
	while node != null:
		if node == self:
			return null
		if node is Node3D and node.is_in_group("enemy") and node.has_method("take_damage"):
			return node
		node = node.get_parent()
	return null


func _is_attacking() -> bool:
	if _tree == null:
		return false
	var playback := _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback == null:
		return false
	return playback.get_current_node() == "Attack"


func _cancel_attack() -> void:
	if _tree == null:
		return
	var playback := _tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback != null and playback.get_current_node() == "Attack":
		playback.travel("Locomotion")
	_tree.set("parameters/Attack/TimeScale/scale", 1.0)
