---
name: arena-enemies
description: >
  Builds the Heaven and Hell arena foes as roles on one state machine, with a
  windup and a single attack ticket. Use when adding enemy AI, telegraphs,
  angels and demons, anjos e demônios, IA de inimigos, or telegrafar. Use when
  the user runs /arena-enemies.
---

# Arena enemies

Angels and demons share one brain. Faction, mesh, palette, reach, health, and which moves they own are data. A second behavior stack is a bug. The slice holds at most three types.

Player attacks are `godot-melee-combat`. What the arena is allowed to contain is `vertical-slice`.

## Machine

States: Idle, Approach, Strafe, Windup, Attack, Recover, Hitstun, Dead.

- Windup has no hit shape. The swing cannot retarget. Recover cannot chain into another swing.
- The tell is the windup pose, then a glint or a sound, then the hit. A harder hit gets a longer tell. Add a floor decal only when the swing is off camera.
- Enemy swings use the hit-window rules in `godot-melee-combat`.

## Tickets

- One melee ticket. Everyone else circles. Approach and retreat are radial. Strafe is angular.
- After a swing, that enemy and the ticket both cool down.
- Only the near group may melee. The far group waits, or fires one obvious ranged tell. Do not stack simultaneous melees. Do not swing from off screen.
- Roles differ by rule, not by a new script. Fodder dies to any arc. One type must be hit from the side or after the recall. One is the heavy.

## Stay small

- No navigation mesh until an enemy is stuck on real geometry. A boxed arena with primitive collision should not need one.
- No behavior tree and no LimboAI while three types still fit this machine.
- No boss brain, no chase-across-the-level AI, and no second scene per faction.
- Show one faction's rule in empty space before both factions share the arena. Seal the arena until the wave ends.

## Sources

- https://www.reddit.com/r/godot/comments/1licf8p/ai_the_good_one_showcase_battle_circle_enemy/
- https://www.reddit.com/r/godot/comments/1mf3zjq/is_attack_telegraphing_necessary_or_a_distraction/
- https://www.gamedeveloper.com/design/enemy-design-and-enemy-ai-for-melee-combat-systems
