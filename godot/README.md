# Tertistopia — Native Godot Project

This directory contains the native Godot project. The React/Vite application at the repository root is a separate development workbench and is not the game runtime.

## Engine baseline

- Godot 4.3-compatible project format
- Android landscape target
- 1280 × 720 reference viewport
- Compatibility renderer
- Control anchors and containers for UI scaling

## Open the project

1. Install Godot 4.3 or a compatible Godot 4.x release.
2. Open Godot Project Manager.
3. Import the `project.godot` file in this directory.
4. Run the project (F6/F5, or the Run Project button).

## Current scope

Implemented:
- Native Godot project configuration.
- Main menu and scene navigation, with the Tertistopia title and menu group centered on screen.
- A first playable Tetris prototype: 10 × 24 board, seven tetrominoes, independent true-random draws, clockwise in-place rotation, movement, gravity, soft drop, hard drop, three-piece preview, and line clearing.
- Touchscreen controls are grouped by position: Left/Right on the left, Soft Drop/Hard Drop beneath the board, and Rotate on the right.
- A live ghost/landing projection shows where the active tetromino will land if hard-dropped; it follows movement and rotation.
- Tetromino tiles retain their approved element identity in board data.

Not implemented:
- Elemental reaction resolution and gray reacted-tile behavior.
- Combat, enemies, enemy counters, or boss logic.
- Roguelike map, classes, rewards, equipment, shops, or economy.
- Difficulty selection and approved difficulty-specific gravity values. The current gravity/soft-drop timings are prototype defaults only, not balance decisions.
- Final rotation/wall-kick behavior, spawn/top-out rules, and final art palette.
- Meta Upgrade nodes, costs, effects, or save persistence.
- Android export preset, signing configuration, APK, or device validation.

## Core test

A headless GDScript check is available at `tests/test_tetris_core.gd`. Run it with:

```sh
godot --headless --path godot --script res://tests/test_tetris_core.gd
```


The detailed design specification is in the repository's root `Handoff.md`. Do not invent unresolved mechanics or balance values while implementing the next milestones.
