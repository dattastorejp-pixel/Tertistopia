# Claude Graphic Design Handoff — Path of Exile-Style Meta Upgrade Tree

**Project:** Tertistopia  
**Audience:** Claude — Art Director / Graphic Designer  
**Owner:** Project Owner  
**Technical Lead:** ChatGPT  
**Target:** Godot 4.3, Android landscape  
**Working branch:** `feature/tertistopia-foundation`  
**Status:** Approved visual direction; design handoff for visual concept and assets

---

## 1. Read the repository before designing

This handoff is an entry point, not a replacement for the project documentation.

**Please inspect the repository on the working branch and read the relevant project files before proposing or producing designs.** In particular, review:

1. `Handoff.md` — overall game vision, confirmed mechanics and collaboration rules.
2. `godot/docs/meta_upgrade_node.md` — authoritative 298-node catalogue, IDs, node types, effects, prerequisites, branch topology and design status.
3. `godot/docs/meta_upgrade_gameplay_spec.md` — gameplay meaning of node types, prerequisites, specialization choices, repeatable upgrades and blocked/provisional design.
4. `godot/docs/meta_upgrade_implementation_architecture.md` — technical boundaries and planned architecture.
5. `godot/data/meta_upgrade_nodes.csv` — machine-readable runtime catalogue source.
6. `godot/scripts/meta_upgrade/meta_upgrade_catalogue.gd` — current catalogue loader/API.
7. `godot/scripts/meta_upgrade/meta_upgrade_screen.gd` — current Meta Upgrade screen implementation.
8. `godot/scripts/meta_upgrade/meta_upgrade_tree_canvas.gd` — newly added preliminary tree canvas.
9. `godot/tests/test_meta_upgrade_tree.gd` — catalogue/tree validation expectations.
10. Relevant scenes, theme resources, project settings, existing battle UI and other visual assets under `godot/`.

Use the repository's current contents as the source of truth. If a document and runtime implementation appear inconsistent, report the discrepancy rather than silently choosing one.

## 2. Approved visual direction

The Project Owner explicitly approved an **authentic Path of Exile (PoE)-inspired passive skill tree visual language**.

Reference image:
https://assets.maxroll.gg/wordpress/passivetree2-519x506.jpg

The reference is useful for understanding the broad passive-tree concept: a large connected constellation of small passives, notable nodes, keystones and branching paths. The requested direction is PoE-style, not a conventional upgrade menu, not a card grid, and not five separate branch lists.

Create an original Tertistopia identity. Do not copy Path of Exile's proprietary artwork, icons, textures, exact interface assets or distinctive branded elements.

The desired feeling is an ancient magical constellation: expansive, intricate, mysterious, readable, and rewarding to explore.

## 3. Preserve the approved progression exactly

The Meta Upgrade catalogue contains **298 entries**:

| Branch | Entries |
|---|---:|
| Central Hub | 51 |
| Tides | 57 |
| Tempest | 57 |
| Ember | 64 |
| Verdant | 69 |
| **Total** | **298** |

The approved structure has one Central Hub with four outward branches: Tides, Tempest, Ember and Verdant.

The existing catalogue defines the node IDs, branch membership, prerequisites, keystones, specialization forks, repeatable upgrades and design statuses.

**This is a visual-design task, not permission to redesign gameplay.**

Do not:
- Add, remove, rename or invent catalogue nodes.
- Change IDs, effects, prerequisites, branch assignments or progression topology.
- Invent new mechanics, costs, level caps or purchase/refund rules.
- Make provisional or design-pending nodes appear finalized or purchasable.
- Assume that visual proximity creates a gameplay prerequisite.
- Assume that every node is already purchased or available.

If the current data does not provide enough information to place or visually classify a node confidently, flag the issue for the Technical Lead. Do not make up a gameplay relationship.

## 4. Desired full-tree composition

Design one continuous, interconnected 2D passive-tree map.

- Central Hub is the visual anchor near the center.
- Tides, Tempest, Ember and Verdant extend outward as distinct regions.
- Each branch should feel like part of the same constellation, not a separate menu.
- Prerequisite routes must be visually traceable.
- Forks must communicate a meaningful choice between mutually exclusive paths.
- The tree should feel expansive when zoomed out and detailed when zoomed in.
- The full tree should remain visually balanced and navigable on a landscape phone screen.

Use organic cluster composition and varied route silhouettes where appropriate, while keeping every visual connection faithful to the actual prerequisite graph. Avoid arbitrary lines that imply false dependencies.

The current canvas script is a preliminary functional scaffold. Its present node placement is not a final art/layout specification. You may recommend a better visual arrangement, but any proposed node coordinates or connection routing must preserve the actual approved graph and be passed to the Technical Lead for integration.

## 5. Node hierarchy and visual states

Develop a cohesive visual system for the catalogue's actual node types and gameplay states. Confirm exact type strings and design statuses by inspecting the data.

At minimum, explore:

### Ordinary passive nodes
- Small circular or medallion-like nodes.
- Simple, recognizable emblem at gameplay zoom.
- Restrained border and glow.
- Visually subordinate to notable and keystone nodes.

### Notable / major passive nodes
- Larger silhouette and more elaborate frame.
- Stronger emblem treatment.
- Clear hierarchy without overwhelming nearby nodes.

### Grand Keystone nodes
- Largest and most distinctive node treatment.
- Unique original emblem/artwork and ornamental frame.
- Strong visual emphasis as major branch milestones.

### Exclusive Fork nodes
- Distinctive choice/specialization presentation.
- The competing paths should be visually legible.
- Communicate that only one specialization can be selected, without inventing new mechanics.

### Repeatable nodes
- Distinct repeatable-node treatment.
- Provide a clear place for a level counter, e.g. `0/50` where the catalogue specifies that maximum.
- Do not assume all repeatables share the same maximum.

### Design and ownership states
Prepare visual treatments for:
- Locked / prerequisite not met.
- Available / eligible to inspect or allocate (only if the eventual state model supports it).
- Allocated / owned.
- Selected / focused.
- Repeatable with current level.
- Provisional or design-pending.

A node's visual state must not falsely imply that purchase, ownership or eligibility logic is already implemented. The current screen is a catalogue/tree viewer; purchase, currency, save and refund systems are separate future phases.

## 6. Branch identity

Create four related but distinguishable branch identities, plus a central identity.

| Region | Theme direction | Starting visual cues |
|---|---|---|
| Central Hub | Core / Arcane | Violet, silver, ancient geometry, central sigil |
| Tides | Water | Blue, flowing forms, aquatic / tidal motifs |
| Tempest | Wind / Storm | Storm energy, wind-carved shapes, lightning motifs |
| Ember | Fire | Warm orange-red, embers, heat, forged metal |
| Verdant | Nature | Green, roots, leaves, organic growth |

These are starting directions, not fixed final color values. Coordinate the palette with the existing Tertistopia art direction and ensure the regions remain distinguishable without relying on color alone. Use emblem shapes, frames, textures and symbols to support color accessibility.

## 7. Map navigation and node inspection UI

The intended interaction model is:
- Drag to pan around the tree.
- Pinch to zoom.
- Tap a node to select and inspect it.
- Search a node by name or ID and jump/focus to it.
- Navigate to a branch without replacing the unified map with a branch list.

Design the supporting UI for:
- Compact branch navigation.
- Search field and search result/focus feedback.
- Zoom/pan affordances and optional reset/recenter control.
- Node details panel.

The details panel should be able to display the data already present in the catalogue:
- Node name.
- Node type/category.
- Branch.
- Effect/description.
- Prerequisites.
- Design status.
- Repeatable level information when supplied by the eventual profile system.

Costs, permanent-currency balance, ownership and purchase/refund actions are not currently available as implemented systems. Do not fabricate these values or make them look functional in the design. You may reserve space for future integration, clearly marking it as a future placeholder in your handoff.

## 8. Android and readability requirements

Target: Android landscape, with 1280×720 as a useful reference canvas. Inspect project settings and existing UI scaling before fixing dimensions.

Priorities:
- Touch targets must be practical on a phone.
- Node emblems must remain identifiable at the expected zoom level.
- Connecting paths must remain visible without overpowering nodes.
- Labels should appear at appropriate zoom levels rather than cluttering the entire overview.
- Details panel should adapt to narrower landscape screens.
- UI must retain clear contrast and readable typography.
- Visual effects must be restrained enough for stable Android performance.
- Avoid tiny decorative text that is only legible on desktop.

Please include recommendations for minimum touch-target sizes, label visibility thresholds, panel behavior and responsive scaling.

## 9. Requested deliverables

Work in these stages and keep each output reviewable.

### Stage A — Repository and visual audit
- Read the repository files listed above and inspect relevant current UI/assets.
- Summarize the existing visual foundation and implementation constraints.
- Identify visual risks in the current preliminary canvas.
- Do not modify gameplay design.

### Stage B — Full-tree concept
- Produce a landscape full-screen concept of the complete interconnected tree.
- Show the Central Hub and all four outward branches.
- Demonstrate realistic node density and prerequisite path readability.
- Establish a coherent original Tertistopia fantasy identity.
- Show how the map looks both at overview scale and at a closer zoom.

### Stage C — Node visual kit
- Design ordinary, notable, keystone, fork and repeatable node families.
- Show locked, available, selected, allocated and pending states.
- Provide close-up examples at realistic mobile sizes.
- Include a legend that explains node frames and states.

### Stage D — Details and navigation UI
- Design the node inspection panel.
- Design branch navigation, search, focus feedback and zoom controls.
- Show how the UI adapts to a landscape phone aspect ratio.
- Keep the map as the primary visual focus.

### Stage E — Asset inventory and production specification
For every proposed asset, provide:
- Asset name and intended use.
- Required dimensions / resolution.
- File format and transparency requirements.
- Whether it is a reusable sprite, atlas item, texture, font or background.
- Nine-patch / scalable-frame requirements if applicable.
- Naming convention.
- Whether it can be generated procedurally instead of shipped as an image.
- Any licensing/source restrictions.

### Stage F — Godot integration handoff
Provide a practical implementation-ready design spec for Godot 4.3:
- Palette with exact color values.
- Node dimensions and frame hierarchy.
- Emblem/icon dimensions.
- Connection-line styles and thicknesses at reference scale.
- Typography and font sizes.
- Spacing, panel dimensions and responsive behavior.
- State-to-style mapping.
- Recommended texture filtering and import settings.
- Animation descriptions and performance considerations.
- Suggested asset directory structure and filenames.

Do not commit code or alter repository files as part of the design task unless the Project Owner explicitly asks. The Technical Lead owns code integration.

## 10. Collaboration and approval

- Project Owner makes final decisions.
- Claude owns visual concept, art direction and asset specifications.
- ChatGPT is Technical Lead and owns Godot architecture, integration, code review and tests.
- Major visual direction changes should be presented for approval before being treated as final.
- Clearly label concepts as proposals until approved.
- Do not claim assets are integrated or tested when they are only mockups.

## 11. Final creative objective

When a player opens Meta Upgrade, they should see a vast, interconnected ancient power constellation—not a list of upgrades.

The tree should communicate scale, discovery, specialization and long-term progression. Its visual language should be immediately recognizable as inspired by the Path of Exile passive-tree experience while remaining unmistakably Tertistopia.

**Please begin with Stage A: inspect the repository and return the visual audit before moving into the full-tree concept.**
