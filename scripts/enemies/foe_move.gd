class_name FoeMove
extends Resource

## One swing. Light, heavy, and special share this shape. The arena brain
## keeps a single Attack state and reads the numbers from the chosen move.

enum Kind { LIGHT, HEAVY, SPECIAL }

@export var kind := Kind.LIGHT
@export var damage := 1
@export var windup_time := 0.5
@export var active_time := 0.16
@export var recover_time := 0.85
@export var cooldown := 1.05
@export var ticket_cooldown := 0.8
@export var knockback := 7.0
@export var lift := 1.5


static func preset(kind: Kind) -> FoeMove:
	var move := FoeMove.new()
	move.kind = kind
	match kind:
		Kind.LIGHT:
			pass
		Kind.HEAVY:
			move.damage = 2
			move.windup_time = 0.8
			move.active_time = 0.18
			move.recover_time = 1.05
			move.cooldown = 1.25
			move.ticket_cooldown = 1.0
			move.knockback = 11.0
			move.lift = 2.4
		Kind.SPECIAL:
			move.damage = 2
			move.windup_time = 1.0
			move.active_time = 0.2
			move.recover_time = 1.2
			move.cooldown = 1.6
			move.ticket_cooldown = 1.15
			move.knockback = 8.0
			move.lift = 1.2
	return move
