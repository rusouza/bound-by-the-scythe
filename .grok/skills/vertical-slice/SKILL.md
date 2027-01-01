---
name: vertical-slice
description: >
  Guards the scope of Bound by the Scythe. The first playable is one arena
  fight, not a campaign. Use when asked for inventory, a dialogue tree, an open
  world, quests, a skill tree, procedural levels, loot, crafting, a second mode,
  fatia vertical, o que adiar, or escopo. Use when the user runs /vertical-slice.
---

# Vertical slice

One sealed, flat arena. One soldier, one heavy scythe, two factions on one AI, one fight with a start, a spike, and an end. A stranger finishes it with no coach. Greybox the loop before final art.

The other skills own the implementation:

- `godot-third-person` — body and camera
- `godot-melee-combat` — heavy arc, dodge, recall
- `scythe-possession` — meter and voice
- `arena-enemies` — the wave
- `godot-engine-limits` — Jolt and GL Compatibility

Art generation stays in the existing `game-assets` and `imagine` skills. Do not add a new art skill.

## In the slice

- Primitive collision (box or capsule), not a concave trimesh dungeon.
- Camera-relative run, one heavy scythe, one dodge, hitstun, death.
- Two or three enemies, one attack ticket, readable health.
- The scythe meter and a few voice lines that change this fight.
- A whoosh on the active frame of the three verbs. Silence there means the slice is not done.

## Not in the slice

Do not add these unless the user explicitly overrides this skill: inventory, dialogue graph, skill tree, loot, shops, crafting, morality screen, open world, second arena, procedural rooms, save slots, ragdolls, combo trees, quests, chase AI, puzzles.

Park the idea in a note. Do not put it in the scene tree. Do not balance a shop. Do not switch the renderer to chase a look. Do not add a second enemy kit that is secretly a second AI.

## Sources

- https://www.reddit.com/r/godot/comments/1nsobsi/i_should_have_made_small_games_thoughts_after/
- https://www.gamedeveloper.com/design/level-design-for-melee-combat-systems
