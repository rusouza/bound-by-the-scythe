extends CanvasLayer

## Reads the soldier. Possession stays at 0 until the meter exists.

@onready var _health_fill: ColorRect = $Root/Bars/HealthTrack/Fill
@onready var _health_value: Label = $Root/Bars/HealthRow/Value
@onready var _possession_fill: ColorRect = $Root/Bars/PossessionTrack/Fill
@onready var _possession_value: Label = $Root/Bars/PossessionRow/Value

var _player: Node


func _ready() -> void:
	_player = get_parent()
	_apply()


func _process(_delta: float) -> void:
	_apply()


func _apply() -> void:
	if not is_instance_valid(_player):
		return
	var max_health := maxi(int(_player.get("max_health")), 1)
	var health := clampi(int(_player.get("health")), 0, max_health)
	_set_fill(_health_fill, float(health) / float(max_health))
	_health_value.text = "%d/%d" % [health, max_health]
	var possession := clampf(float(_player.get("possession")), 0.0, 1.0)
	_set_fill(_possession_fill, possession)
	_possession_value.text = "%d%%" % int(round(possession * 100.0))


func _set_fill(fill: ColorRect, ratio: float) -> void:
	fill.anchor_right = clampf(ratio, 0.0, 1.0)
	fill.offset_left = 0.0
	fill.offset_right = 0.0
