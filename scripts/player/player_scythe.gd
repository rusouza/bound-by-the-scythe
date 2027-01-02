extends Node
class_name PlayerScythe

const SCYTHE_SCALE := 0.72
const GRIP_LOCAL := Vector3(0.0, 0.46, 0.0)
const PALM_LOCAL := Vector3(0.0, 0.09, 0.0)

@onready var _weapon: Node3D
@onready var _skeleton: Skeleton3D
@onready var _anim: AnimationPlayer

func setup(weapon: Node3D, skeleton: Skeleton3D, anim: AnimationPlayer) -> void:
	_weapon = weapon
	_skeleton = skeleton
	_anim = anim

func seat() -> void:
	_seat_scythe()

func _seat_scythe() -> void:
	if _anim == null or _skeleton == null or _weapon == null:
		return
	var library = _anim.get_animation_library("")
	if library == null or not library.has_animation("idle"):
		return
	var idle = library.get_animation("idle")
	_hold_pose(idle)
	var hand = _skeleton.find_bone("mixamorig_RightHand")
	if hand < 0:
		push_error("Right hand bone is missing")
		return
	var hand_basis = _skeleton.get_bone_global_pose(hand).basis
	var shaft = Vector3(-0.18, 0.90, -0.15).normalized()
	var blade = Vector3(-0.2, 0.02, 1.0)
	blade = (blade - shaft * blade.dot(shaft)).normalized()
	var carried = Basis(blade, shaft, blade.cross(shaft)).orthonormalized()
	var rotation = hand_basis.inverse() * carried
	var origin = rotation * (GRIP_LOCAL * SCYTHE_SCALE)
	_weapon.transform = Transform3D(rotation.scaled(Vector3.ONE * SCYTHE_SCALE), PALM_LOCAL - origin)

func _hold_pose(clip: Animation) -> void:
	for track in clip.get_track_count():
		if clip.track_get_key_count(track) == 0:
			continue
		var path = String(clip.track_get_path(track))
		if not path.begins_with("Skeleton3D:"):
			continue
		var bone = _skeleton.find_bone(path.trim_prefix("Skeleton3D:"))
		if bone < 0:
			continue
		var value = clip.track_get_key_value(track, 0)
		match clip.track_get_type(track):
			Animation.TYPE_ROTATION_3D:
				_skeleton.set_bone_pose_rotation(bone, value)
			Animation.TYPE_POSITION_3D:
				_skeleton.set_bone_pose_position(bone, value)
			Animation.TYPE_SCALE_3D:
				_skeleton.set_bone_pose_scale(bone, value)
	_skeleton.force_update_all_bone_transforms()
