---
name: godot-melee-combat
description: >
  Implements the scythe's 3D melee: one attack state, animation-driven hit
  windows, a heavy arc, a dodge, and a visible recall. Use when adding hitboxes,
  combos, attack recovery, hit stop, knockback, AnimationTree, golpe, janela de
  ataque, foice, or combate. Use when the user runs /godot-melee-combat.
---

# Scythe melee

The slice has three verbs: a heavy arc, a short dodge, and one recall that leaves the scythe and brings it back along a visible line. A fourth move, a launcher, or a second weapon waits until a playtest says the heavy already reads as heavy.

Movement and camera are `godot-third-person`. The possession meter is `scythe-possession`. Jolt and the Compatibility renderer are `godot-engine-limits`.

## Weight

- Every swing is windup, active, then recovery. Recovery is the longest phase. A heavy arc is about a second, not a sped-up sword.
- Lock locomotion during windup and active. The dodge may cancel only the last part of recovery. Buffer the next attack for a short window so an early press is kept.
- If a playtest says it feels like a longsword, lengthen the recovery and the arc. Do not add moves.

## One attack state

- States are Idle, Move, Attack, Dodge, Hitstun, and Dead. Pass swing data into the one Attack state. A state per combo hit, or a state for every mix of walk and attack, is a bug.
- Attack outranks idle and move. Leave Attack when the animation ends, or on a marker before the useless tail.
- When the dodge ends, zero leftover horizontal velocity so the slide does not travel farther than the dodge.

## AnimationTree

- The tree owns playback. Do not also call `AnimationPlayer.play` on those clips.
- Point `anim_player` at the imported `AnimationPlayer`. Locomotion is a blend space driven by speed. Attacks are states.
- Attack transitions use Advance Mode Enabled. The return to locomotion uses Switch Mode At End. Set `advance_expression_base_node` to the body, or expressions such as `is_on_floor()` run on the tree.
- Do not turn on root motion unless the clip has a `root_motion_track` of type position 3D, rotation 3D, or scale 3D. Read `get_root_motion_position()` and `get_root_motion_rotation()` in `_physics_process` and feed `move_and_slide()`. Do not also add coded speed on that axis. `get_root_motion_transform()` is Godot 3.
- Import humanoids in a T-pose. Blends take the shortest rotation from the rest pose.
- On an interrupt, resume the clip from the stored time. Do not restart the swing at frame 0.
- Call-method track keys do not fire in the editor preview.

## Hit window

- Do not deal damage from `body_entered` alone. A wide blade is often already overlapping, so the enter signal never fires.
- Open the window from an animation method track or a frame range. Inside that window, query immediately. `ShapeCast3D` with `target_position` of `Vector3.ZERO` and `force_shapecast_update()` returns overlaps in the same physics frame. `Area3D` does not.
- If an `Area3D` shape is toggled instead, set `CollisionShape3D.disabled` with `set_deferred()`. The overlap list stays stale until the next physics step.
- Give each swing an id. One hit per target per swing. A wide arc may cleave. Remember victims for that id.
- Put the scythe mesh and the hit shape on a `BoneAttachment3D` (`bone_name` on the hand bone). The hit volume follows the arc. Do not author the hit shape in the modeling tool.
- The hit shape has no collision layer of its own. Its mask scans only the hurtbox layer. Sharing layer 1 with the owner makes the weapon hit its wielder.
- Name the layers in Project Settings.

## Hit reaction

- Knockback writes the victim's `velocity` when the victim is a `CharacterBody3D`.
- Hit stop pauses the attacker and the victim. Set their `AnimationNodeTimeScale` to `0.0` for a few frames and do not advance those two bodies during that window. Restore the scale. `Engine.time_scale` freezes the whole game, including unrelated systems, and does not affect audio.
- Start the hit-react pose with no crossfade. Play a whoosh on the active frame.

## Recall

The recall is a visible travel through the arena, not a teleport. The player must be able to line bodies up along that path. It uses the same hit-window rules.

## Sources

- https://docs.godotengine.org/en/stable/classes/class_shapecast3d.html
- https://docs.godotengine.org/en/stable/classes/class_collisionshape3d.html
- https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html
- https://docs.godotengine.org/en/stable/classes/class_animationnodetimescale.html
- https://docs.godotengine.org/en/stable/classes/class_boneattachment3d.html
