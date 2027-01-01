---
name: godot-engine-limits
description: >
  Keeps Bound by the Scythe on built-in Jolt Physics and the GL Compatibility
  renderer, and blocks Godot 3 patterns plus Forward+-only effects. Use when
  touching physics, Jolt, shadows, particles, shaders, GL Compatibility, D3D12,
  Forward+, física, sombras, or partículas. Use when the user runs
  /godot-engine-limits.
---

# Engine limits

This project is Godot 4.8. `project.godot` sets `physics/3d/physics_engine` to `Jolt Physics` and `renderer/rendering_method` to `gl_compatibility`. Do not change either to make a tutorial compile. Do not install the godot-jolt extension. It is maintenance-only, and its settings under `physics/jolt_3d` conflict with the built-in module.

## Jolt

Built-in settings live under `physics/jolt_physics_3d`, not `physics/jolt_3d`.

- An `Area3D` sees a `StaticBody3D` only when `physics/jolt_physics_3d/simulation/areas_detect_static_bodies` is on. Turn it on only for a query that needs static bodies. Melee should target hurtboxes, not the floor.
- Joint soft-limit properties warn and do nothing. There are no `JoltHingeJoint3D`-style nodes.
- Jolt shrinks a shape by its margin, then adds the shell. Odd normals on a small hit shape are that margin. Lower `collisions/collision_margin_fraction` if a query is wrong. Do not leave Jolt because of it.
- Active-edge and enhanced internal-edge removal do not fix ghost collisions between two different bodies. The arena floor is a primitive, not a `ConcavePolygonShape3D`.
- `intersect_ray()` `face_index` stays `-1` until `queries/enable_ray_cast_face_index` is on. Enabling it costs about 25% more memory on concave shapes. Do not enable it for this slice.
- Do not write `position` every frame on a physics body. Do not stand a `CharacterBody3D` on thin rigid edges.

## Renderer

Compatibility uses the OpenGL driver. Forward+ and Mobile use Vulkan, Direct3D 12, or Metal through RenderingDevice.

`project.godot` also sets `rendering_device/driver.windows` to `d3d12`. Compatibility does not use that driver. Do not switch `rendering_method` so the D3D12 line takes effect unless the user asks. Do not describe the running game as D3D12 while the method is Compatibility.

While the method is Compatibility, do not add CompositorEffects, volumetric fog, particle trails, particle SDF collision, VoxelGI, SDFGI, screen-space indirect lighting, screen-space reflections, PCSS, light projector textures, contact shadows, depth of field, TAA, FSR2, FXAA, SMAA, compute shaders, or HDR output. Screen texture and depth texture do exist. The normal/roughness buffer does not.

Default light budget is 8 omni lights and 8 spot lights per mesh. Shadowed lights are extra passes and blend in sRGB, so they do not match unshadowed lights. Use one shadowed directional light plus a few local lights.

A black view after a renderer toggle is a stale `.godot` cache. Clear that cache before changing the method again. `.godot/` stays gitignored.

## Godot 3

Do not port these: `KinematicBody`, `move_and_slide(velocity, up)`, `get_root_motion_transform()`.

## Sources

- https://docs.godotengine.org/en/stable/tutorials/physics/using_jolt_physics.html
- https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
