extends CharacterBody3D

## Fodder, flanker, and heavy share this machine. The cone scene only fills
## in mesh, reach, and health. The collider stays a capsule: a pointed cone
## shape snags on the arena steps, and CharacterBody3D never writes position.

const _Ticket := preload("res://scripts/enemies/attack_ticket.gd")

enum State { IDLE, APPROACH, STRAFE, WINDUP, ATTACK, RECOVER, HITSTUN, DEAD }

@export var max_health := 3
@export var move_speed := 2.5
@export var strafe_speed := 1.7
@export var attack_damage := 1
@export var melee_range := 1.4
@export var near_range := 6.5
@export var windup_time := 0.5
@export var active_time := 0.16
@export var recover_time := 0.85
@export var hitstun_time := 0.3
@export var attack_cooldown := 1.05
@export var ticket_cooldown := 0.8

var health := 0
var state := State.IDLE

var _state_time := 0.0
var _attack_ready_at := 0.0
var hitstop_left := 0.0
var _aim := Vector3.FORWARD
var _already_hit: Dictionary = {}
var _strafe_sign := 1.0
var _material: StandardMaterial3D

@onready var _model: Node3D = $Model
@onready var _hit: ShapeCast3D = $HitCast
@onready var _health_label: Label3D = $HealthLabel


func _ready() -> void:
	add_to_group("enemy")
	motion_mode = MOTION_MODE_GROUNDED
	floor_snap_length = 0.2
	health = max_health
	_strafe_sign = 1.0 if get_instance_id() % 2 == 0 else -1.0
	_hit.enabled = false
	_hit.target_position = Vector3.ZERO
	_hit.add_exception($Hurtbox)
	var mesh := $Model/Cone as MeshInstance3D
	_material = (mesh.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
	mesh.material_override = _material
	_refresh_health()


func is_alive() -> bool:
	return state != State.DEAD


func hold_hitstop(seconds: float) -> void:
	hitstop_left = maxf(hitstop_left, seconds)


func take_damage(amount: int, knockback: Vector3 = Vector3.ZERO) -> void:
	if state == State.DEAD:
		return
	health = maxi(health - amount, 0)
	_refresh_health()
	_hit.enabled = false
	_Ticket.release(self)
	_attack_ready_at = _now() + 0.45
	if health == 0:
		velocity = Vector3.ZERO
		_enter(State.DEAD)
		return
	velocity.x = knockback.x
	velocity.z = knockback.z
	if knockback.y > velocity.y:
		velocity.y = knockback.y
	_enter(State.HITSTUN)


func _physics_process(delta: float) -> void:
	if hitstop_left > 0.0:
		hitstop_left = maxf(hitstop_left - delta, 0.0)
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if not is_on_floor():
		velocity.y -= _gravity() * delta
	_state_time += delta
	match state:
		State.DEAD:
			_slide_horizontal(delta, 14.0)
			_model.rotation.x = -1.2
		State.HITSTUN:
			_slide_horizontal(delta, 10.0)
		State.WINDUP, State.ATTACK, State.RECOVER:
			_halt_horizontal()
			_face(_aim, delta)
			if state == State.RECOVER:
				_paint_idle()
				_model.rotation.x = lerpf(_model.rotation.x, 0.0, 1.0 - exp(-8.0 * delta))
			else:
				_paint_tell(delta)
		_:
			_paint_idle()
			_model.rotation.x = lerpf(_model.rotation.x, 0.0, 1.0 - exp(-8.0 * delta))
			_chase(_living_player(), delta)
	move_and_slide()
	_advance_state()


func _advance_state() -> void:
	match state:
		State.HITSTUN:
			if _state_time >= hitstun_time:
				_enter(State.IDLE)
		State.WINDUP:
			if _state_time >= windup_time:
				_enter(State.ATTACK)
		State.ATTACK:
			_resolve_hits()
			# Damage taken inside the swing may already have left ATTACK.
			if state == State.ATTACK and _state_time >= active_time:
				_enter(State.RECOVER)
		State.RECOVER:
			if _state_time >= recover_time:
				_enter(State.IDLE)


func _chase(target: Node3D, delta: float) -> void:
	if target == null:
		_halt_horizontal()
		_enter_if(State.IDLE)
		return
	var to_target := _flat_to(target)
	var distance := to_target.length()
	if distance > 0.001:
		_aim = to_target / distance
	_face(_aim, delta)
	var height_gap := absf(target.global_position.y - global_position.y)
	if distance <= melee_range and height_gap < 1.25 and distance <= near_range and _now() >= _attack_ready_at and _Ticket.try_claim(self):
		_halt_horizontal()
		_enter(State.WINDUP)
		return
	var desired := Vector3.ZERO
	if distance > melee_range:
		desired = _aim * move_speed
		_enter_if(State.APPROACH)
	else:
		if _state_time > 1.4:
			_strafe_sign *= -1.0
			_state_time = 0.0
		var tangent := Vector3(-_aim.z, 0.0, _aim.x) * _strafe_sign
		desired = tangent * strafe_speed
		if distance < melee_range * 0.82:
			desired -= _aim * move_speed
		_enter_if(State.STRAFE)
	desired += _separation()
	velocity.x = desired.x
	velocity.z = desired.z


func _resolve_hits() -> void:
	_hit.enabled = true
	_hit.force_shapecast_update()
	for index in _hit.get_collision_count():
		var victim := _body_with_damage(_hit.get_collider(index))
		if victim == null or _already_hit.has(victim.get_instance_id()):
			continue
		_already_hit[victim.get_instance_id()] = true
		var away := victim.global_position - global_position
		away.y = 0.0
		if away.length_squared() < 0.001:
			away = _aim
		else:
			away = away.normalized()
		victim.take_damage(attack_damage, away * 7.0 + Vector3.UP * 1.5)


func _enter(next: State) -> void:
	state = next
	_state_time = 0.0
	match next:
		State.ATTACK:
			_already_hit.clear()
			_hit.enabled = true
		State.RECOVER:
			_hit.enabled = false
			_Ticket.release(self)
			_Ticket.hold_off(ticket_cooldown)
			_attack_ready_at = _now() + attack_cooldown
		State.DEAD:
			_hit.enabled = false
			_Ticket.release(self)
			_material.albedo_color = Color(0.16, 0.12, 0.12)
			_material.emission_enabled = false
		State.HITSTUN, State.IDLE:
			_hit.enabled = false


func _enter_if(next: State) -> void:
	if state != next:
		_enter(next)


func _living_player() -> Node3D:
	var best: Node3D = null
	var best_dist := INF
	for node in get_tree().get_nodes_in_group("player"):
		if not node is Node3D:
			continue
		if node.has_method("is_alive") and not node.is_alive():
			continue
		var dist := global_position.distance_squared_to((node as Node3D).global_position)
		if dist < best_dist:
			best_dist = dist
			best = node
	return best


func _body_with_damage(collider: Object) -> Node3D:
	var node := collider as Node
	while node != null:
		if node == self or node.is_in_group("enemy"):
			return null
		if node is Node3D and node.has_method("take_damage"):
			return node as Node3D
		node = node.get_parent()
	return null


func _separation() -> Vector3:
	var push := Vector3.ZERO
	for node in get_tree().get_nodes_in_group("enemy"):
		if node == self or not node is Node3D:
			continue
		var offset: Vector3 = global_position - (node as Node3D).global_position
		offset.y = 0.0
		var dist := offset.length()
		if dist > 0.001 and dist < 1.3:
			push += (offset / dist) * (1.3 - dist) * 2.0
	return push


func _flat_to(target: Node3D) -> Vector3:
	var offset := target.global_position - global_position
	offset.y = 0.0
	return offset


func _face(direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.0001:
		return
	# Yaw only. Slerping the whole body basis tips the capsule and wedges it in the floor.
	var yaw := atan2(-direction.x, -direction.z)
	rotation = Vector3(0.0, lerp_angle(rotation.y, yaw, 1.0 - exp(-12.0 * delta)), 0.0)


func _paint_tell(delta: float) -> void:
	var lean := -0.5 if state == State.WINDUP else -0.2
	_model.rotation.x = lerpf(_model.rotation.x, lean, 1.0 - exp(-10.0 * delta))
	var glint := state == State.ATTACK or (state == State.WINDUP and _state_time >= windup_time - 0.14)
	_material.emission_enabled = glint
	_material.emission = Color(1.0, 0.42, 0.18)
	_material.emission_energy_multiplier = 2.2 if glint else 0.0


func _paint_idle() -> void:
	if _material == null or state == State.DEAD:
		return
	_material.emission_enabled = false
	_material.emission_energy_multiplier = 0.0


func _refresh_health() -> void:
	_health_label.text = str(health)


func _halt_horizontal() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


func _slide_horizontal(delta: float, rate: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, rate * delta)
	velocity.z = move_toward(velocity.z, 0.0, rate * delta)


func _gravity() -> float:
	return float(ProjectSettings.get_setting("physics/3d/default_gravity"))


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
