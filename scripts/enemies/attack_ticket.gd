extends RefCounted

## One melee ticket for the whole arena. The holder is the only foe allowed
## to leave windup. Everyone else keeps circling until the swing cools down.

static var _holder: Node = null
static var _free_at := 0.0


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


static func hold_off(duration: float) -> void:
	_free_at = _now() + duration


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
