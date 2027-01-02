class_name FoeKit
extends Resource

## What changes per enemy. Duplicate this resource, set the health and the
## three moves, and point another scene at the same arena brain.

@export var max_health := 3
@export var light: FoeMove
@export var heavy: FoeMove
@export var special: FoeMove
## Slice of the same roll. Special is checked first, then heavy.
## Light takes whatever is left. Zero keeps that move in the kit without using it.
@export_range(0.0, 1.0, 0.05) var heavy_weight := 0.0
@export_range(0.0, 1.0, 0.05) var special_weight := 0.0


static func fallback() -> FoeKit:
	var kit := FoeKit.new()
	kit.light = FoeMove.preset(FoeMove.Kind.LIGHT)
	kit.heavy = FoeMove.preset(FoeMove.Kind.HEAVY)
	kit.special = FoeMove.preset(FoeMove.Kind.SPECIAL)
	return kit


func pick() -> FoeMove:
	var roll := randf()
	if special != null and roll < special_weight:
		return special
	if heavy != null and roll < special_weight + heavy_weight:
		return heavy
	if light != null:
		return light
	if heavy != null:
		return heavy
	return special
