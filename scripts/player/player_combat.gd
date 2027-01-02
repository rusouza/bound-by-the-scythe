extends Node
class_name PlayerCombat

const ATTACK_LENGTH := 1.05
const WINDUP_END := 0.32
const ACTIVE_END := 0.62
const ATTACK_BUFFER := 0.18
const ATTACK_DAMAGE := 1
const DODGE_SPEED := 8.0
const DODGE_LENGTH := 0.28
const DODGE_IFRAMES := 0.18
const DODGE_COOLDOWN := 0.5
const DODGE_CANCEL_AT := 0.84
const HITSTOP := 0.06

var attack_requested := false
var dodge_requested := false
var _stun := 0.0
var _attack_buffer := 0.0
var _attack_time := 0.0
var _hitstop := 0.0
var _window_open := false
var _whoosh_played := false
var _attacking_prev := false
var _hit_ids: Dictionary = {}
var _dodge_dir := Vector3(0, 0, -1)
var _dodge_cooldown := 0.0
var _iframe_left := 0.0
var _dodge_queued := false
var _dodge_latch := false
var _was_dodging := false

@onready var _hit: ShapeCast3D
@onready var _whoosh: AudioStreamPlayer3D

func setup(hit: ShapeCast3D, whoosh: AudioStreamPlayer3D) -> void:
	_hit = hit
	_whoosh = whoosh
	_hit.enabled = false
	_hit.target_position = Vector3.ZERO

func update(delta: float, health: int, attacking: bool) -> void:
	# TODO: move combat logic from original player.gd here
	pass

func take_damage(amount: int, knockback: Vector3, health: int) -> int:
	if health <= 0:
		return 0
	var new_health = maxi(health - amount, 0)
	_stun = 0.35
	_window_open = false
	if _hit:
		_hit.enabled = false
	return new_health
