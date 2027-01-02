extends RefCounted

## One melee ticket for the whole arena. The holder is the only foe allowed
## to leave windup. Everyone else keeps circling until the swing cools down.
## Cooldowns are variable to feel more natural (Insomniac-style).

static var _holder: Node = null
static var _free_at := 0.0
static var _base_cooldown := 1.2
static var _variance := 0.45


static func try_claim(who: Node) -> bool:
	if _holder == who:
		return true
	if is_instance_valid(_holder):
		return false
	if _now() < _free_at:
		return false
	_holder = who
	return true


static func release(who: Node) -> void:
	if _holder == who:
		_holder = null


static func hold_off(duration: float = -1.0) -> void:
	var cd := duration if duration > 0.0 else _random_cooldown()
	_free_at = _now() + cd


static func _random_cooldown() -> float:
	return _base_cooldown + randf_range(-_variance, _variance)


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
