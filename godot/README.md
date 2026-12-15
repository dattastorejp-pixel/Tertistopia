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
- Main menu and scene navigation.
- Placeholder Gameplay, Meta Upgrade, and Settings screens.
- Shared placeholder-screen controller.

Not implemented:
- Tetris board, falling-piece logic, rotation/collision, or touchscreen gameplay controls.
- Elemental reactions, combat, enemies, or boss logic.
- Roguelike map, classes, rewards, equipment, shops, or economy.
- Meta Upgrade nodes, costs, effects, or save persistence.
- Android export preset, signing configuration, APK, or device validation.

The detailed design specification is in the repository's root `Handoff.md`. Do not invent unresolved mechanics or balance values while implementing the next milestones.
