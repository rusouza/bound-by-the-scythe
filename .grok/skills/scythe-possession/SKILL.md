---
name: scythe-possession
description: >
  Makes the demon scythe want the soldier's body as an in-fight meter and a
  voice, not as stolen controls. Use when adding the possession meter, weapon
  voice, resist or give-in, possessão da foice, a arma quer o controle, or
  medidor de corrupção. Use when the user runs /scythe-possession.
---

# Scythe possession

The weapon talks and pushes. The player keeps the sticks and the camera. Combat timing stays in `godot-melee-combat`. Scope stays in `vertical-slice`.

## Meter

- One float, visible in the fight. It rises when hits vary and when dodges are clean. Repeating the same hit pays less. Survival alone must not fill it, or the player learns to spam.
- The player spends the meter on one powered arc. That spend is the scythe seizing the body. Resisting is playing the fight well. Giving in is the spend, a harder swing, and a sharper line.
- The spend may change damage, swing speed, or which line plays. If it changes nothing in this fight, cut the meter.
- Do not invert inputs. Do not randomize controls. Do not start a button-mash QTE. If the user later asks for a prompt, telegraph it, count an early press, make failure deal damage rather than wipe the fight, and let it be skipped.

## Voice

- One-shot audio plus an optional subtitle. Lines name a threat or mock a repeated swing. They never move the camera, consume an input, or change attack timing on their own.
- No dialogue graph, affinity simulation, morality screen, or LLM in the slice.
- At most one scripted possession beat, and only after the player has already spent the meter on purpose. Do not hide the best swing inside a cutscene.

## Sources

- https://www.gamedeveloper.com/design/style-meters-and-play-aesthetics-in-death-of-a-wish
- https://www.gamedeveloper.com/design/platinum-games-guide-to-action-game-design
