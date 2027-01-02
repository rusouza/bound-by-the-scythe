extends StaticBody3D

## Greybox stand-in at the far end of the arena. It does not fight.
## The scythe hits the hurtbox, the same way it hits a foe.

@export var max_health := 40
var health := 40

const _FILL_WIDTH := 7.6

@onready var _fill: MeshInstance3D = $HealthBar/Fill
@onready var _value: Label3D = $HealthBar/Value
@onready var _hurtbox: Area3D = $Hurtbox


func _ready() -> void:
	add_to_group("enemy")
	health = max_health
	_refresh()


func is_alive() -> bool:
	return health > 0


func take_damage(amount: int, _knockback: Vector3 = Vector3.ZERO) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	_refresh()
	if health > 0:
		return
	_hurtbox.monitorable = false
	var mesh := $Mesh as MeshInstance3D
	var material := mesh.material_override as StandardMaterial3D
	if material == null:
		return
	material = material.duplicate() as StandardMaterial3D
	mesh.material_override = material
	material.emission_enabled = false
	material.albedo_color = Color(0.08, 0.07, 0.07)


func _refresh() -> void:
	var ratio := clampf(float(health) / float(maxi(max_health, 1)), 0.0, 1.0)
	var width := _FILL_WIDTH * ratio
	_fill.visible = width > 0.01
	_fill.scale.x = maxf(width, 0.001)
	_fill.position.x = -_FILL_WIDTH * 0.5 + width * 0.5
	_value.text = str(health)
