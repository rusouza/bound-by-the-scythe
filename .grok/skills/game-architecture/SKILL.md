# Game Architecture Skill

## Core Principles for Godot Projects

### 1. Component-Based Design
- Prefer composition over deep inheritance.
- Use child nodes as components (e.g. Movement, Combat, Animation, Scythe).
- Each component has a single responsibility.
- The main entity (Player) acts as an orchestrator.

### 2. Communication
- Use signals for loose coupling.
- Avoid direct references between unrelated systems.
- Autoloads for global managers (Save, Game, Audio).

### 3. Data vs Logic
- Use Resources for pure data (stats, configs, items).
- Keep presentation (visuals, animations) separate from game logic.

### 4. Scene Organization
- Keep scenes modular and reusable.
- Instance scenes instead of building everything in code.
- Shallow hierarchies when possible.

### 5. Patterns Common in Action Games (DMC-style)
- State Machines (AnimationTree or custom).
- Hitboxes / Hurtboxes with ShapeCast or Area3D.
- Input buffering for combos.
- Hitstop and camera shake for feedback.
- Possession / resource meters that affect gameplay.

### 6. Scalability Tips
- Avoid God classes (player.gd doing everything).
- Extract systems early (combat, movement, AI).
- Use groups or signals for discovery.

This skill should be consulted whenever discussing architecture, refactoring, or new systems for Bound by the Scythe or similar action games.
