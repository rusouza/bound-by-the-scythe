extends Node
class_name PlayerAnimation

@onready var _skeleton: Skeleton3D
@onready var _anim: AnimationPlayer
var _tree: AnimationTree

func setup(skeleton: Skeleton3D, anim: AnimationPlayer) -> void:
	_skeleton = skeleton
	_anim = anim
	_bind_skin()
	_prepare_library()
	_build_tree()

func get_tree() -> AnimationTree:
	return _tree

func _bind_skin() -> void:
	for child in _skeleton.get_children():
		if child is MeshInstance3D:
			_rebind_mesh(child as MeshInstance3D)

func _rebind_mesh(mesh_node: MeshInstance3D) -> void:
	var source := mesh_node.skin
	if source == null:
		return
	var skin := source.duplicate() as Skin
	for index in skin.get_bind_count():
		var bone := _skeleton.find_bone(skin.get_bind_name(index))
		if bone >= 0:
			skin.set_bind_bone(index, bone)
	mesh_node.skin = skin

func _prepare_library() -> void:
	var source := _anim.get_animation_library("")
	var library := AnimationLibrary.new()
	if source != null:
		for anim_name in source.get_animation_list():
			library.add_animation(anim_name, source.get_animation(anim_name))
	if _anim.has_animation_library(""):
		_anim.remove_animation_library("")
	_anim.add_animation_library("", library)

func _build_tree() -> void:
	_tree = AnimationTree.new()
	_tree.name = "AnimationTree"
	add_child(_tree)
	_tree.anim_player = NodePath("../Model/AnimationPlayer")
	_tree.active = true
