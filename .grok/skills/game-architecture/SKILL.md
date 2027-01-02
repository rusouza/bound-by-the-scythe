---
name: Game Architecture
description: Best practices for structuring Godot 4 games using component-based design, modular systems, and clean architecture patterns.
---

# Game Architecture Skill

This skill guides discussions about game architecture in Godot 4, especially for 3D action games like Bound by the Scythe.

## Core Principles

1. **Composition over Inheritance**
   - Prefer small, focused components (child nodes with their own scripts) over deep inheritance trees.
   - Example: Player has Movement, Combat, Animation, Scythe components instead of one giant Player script.

2. **Single Responsibility**
   - Each script/component does one thing well.
   - Avoid God classes that handle movement + combat + animation + UI.

3. **Communication via Signals**
   - Components should communicate through signals when possible, not direct references.
   - Reduces coupling and makes systems easier to test and reuse.

4. **Autoloads for Global Systems**
   - Use autoloads for managers that need to persist (SaveManager, GameManager, AudioManager).
   - Keep them thin; don't put game logic in autoloads.

5. **Resources for Data**
   - Use custom Resources for stats, enemy definitions, item data, etc.
   - Makes data easy to edit in the inspector and share across systems.

6. **Separation of Concerns**
   - Logic should not depend on specific visual nodes when possible.
   - Presentation (meshes, particles, UI) should react to signals from logic.

## Recommended Structure for Bound by the Scythe

```
scripts/
├── player/
│   ├── player.gd          # orchestrator
│   ├── player_movement.gd
│   ├── player_combat.gd
│   ├── player_animation.gd
│   └── player_scythe.gd
├── enemies/
├── managers/
├── autoloads/
│   └── save_manager.gd
└── ui/
```

## When discussing game features

- Always consider how it fits into the component model.
- Prefer adding a new component over expanding an existing one.
- Suggest signals for cross-system communication.
- Keep the vertical slice focused (movement + basic combat + possession) before adding complexity.

## Sources

- GDQuest modular architecture
- Godot community best practices (Reddit, YouTube)
- Component-based patterns in Godot 4
