---
name: godot-third-person
description: >
  Builds the third-person soldier for Bound by the Scythe: CharacterBody3D,
  camera-relative movement, and a SpringArm3D orbit camera. Use when adding
  player movement, the third-person camera, a spring arm, controle em terceira
  pessoa, câmera, or movimento do jogador. Use when the user runs
  /godot-third-person.
---

# Third-person body

The soldier is a `CharacterBody3D`. The mouse turns a camera pivot. The body does not yaw with the mouse. Combat timing, hitboxes, and the scythe meter live in `godot-melee-combat` and `scythe-possession`. Physics-engine and renderer limits live in `godot-engine-limits`.

## Body

- Root is `CharacterBody3D` plus one capsule `CollisionShape3D`. Do not use `CylinderShape3D` for the body.
- In `_physics_process`, write `velocity`, then call `move_and_slide()` with no arguments. Godot 3's `move_and_slide(velocity, up)` does not exist.
- Use `MOTION_MODE_GROUNDED` and `up_direction` of `(0, 1, 0)`. Apply gravity only when `is_on_floor()` is false.
- Do not move the body by writing `position` every frame. A `CharacterBody3D` ignores impulses. Knockback is a `velocity` write, and it belongs to melee.
- Map input actions, not raw keys: `move_left`, `move_right`, `move_forward`, `move_back`, `jump`, `attack`, `dodge`. Bind keyboard and gamepad.
- The arena floor is flat. Do not add coyote time or a jump buffer unless the user asks.

## Camera

- Rig, parent to child: `Node3D` pivot, `SpringArm3D`, `Camera3D` as a direct child of the arm.
- Leave the arm's Shape empty. A direct `Camera3D` child then uses the camera near-plane pyramid. Any other shape replaces that pyramid. A non-direct camera with an empty shape falls back to a ray.
- `add_excluded_object()` the player's body RID. The arm's collision mask is the world, not the player. An arm that hits the capsule pulls the camera into the body.
- Rotate the pivot in `_process` from `InputEventMouseMotion.screen_relative`. Sensitivity is in radians. Clamp pitch. Looking in `_physics_process` feels choppy.
- Horizontal movement is the pivot basis times the input, with Y flattened. The mesh faces the move direction, or the lock direction while attacking. The body node itself stays unrotated by the mouse.

## Framing

- Keep the fighter and the attacker on screen before a swing. Do not fill the arena with waist-high props that clip the arc or shove the camera into a wall.
- Prefer a soft turn toward the current threat. Do not add a hard lock-on node. Godot has none. If the user asks for lock-on, turn this same pivot toward the target and treat forward as toward that target.

## Animation handoff

Until attacks exist, one `AnimationPlayer` may play idle and run. When `godot-melee-combat` adds an `AnimationTree`, that tree owns playback. Stop calling `AnimationPlayer.play` on those clips.

## Sources

- https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html
- https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html
- https://docs.godotengine.org/en/stable/classes/class_springarm3d.html
- https://docs.godotengine.org/en/stable/getting_started/first_3d_game/02.player_input.html
