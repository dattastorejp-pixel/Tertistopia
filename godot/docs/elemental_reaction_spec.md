# Tertistopia — Elemental Reaction Specification

Status: design specification for implementation. The reaction catalogue and numerical choices in this document are ChatGPT's delegated design decisions. They are not playtested. Runtime implementation status is tracked separately.

## 1. Scope and reaction identity

The catalogue contains 70 definitions:

- 7 two-piece same-element reactions.
- 7 three-piece same-element reactions.
- 21 two-piece mixed-element reactions.
- 35 three-piece, three-distinct-element reactions.

Three-piece groups containing exactly two distinct elements reuse the corresponding two-element pair reaction. Thus Water+Water+Fire and Water+Fire+Fire both resolve as Water+Fire (Vapor), while retaining the three-piece power contribution. A three-piece all-Water group uses the dedicated three-Water reaction (Tsunami).

Tetromino-element mapping: I=Water, O=Earth, T=Chaos, S=Wind, Z=Fire, J=Electric, L=Heal.

## 2. Damage model

For each resolved reaction:

`D = floor(B * A * P * M)`

`P = 1 + (0.05 * N)`

- `B`: base reaction damage; 10 for a two-piece group, 15 for a three-piece group.
- `A`: player attack multiplier, defined as `1 + (attack_bonus_percent / 100)`. At 0% attack bonus, A=1.0.
- `P`: participating-piece multiplier; 1.10 for two pieces and 1.15 for three.
- `M`: catalogue multiplier.
- Round down once, after multiplying all factors.
- Enemy resistance/weakness/affinity modifiers, when designed, are applied after this reaction damage calculation and before HP subtraction.

The catalogue multiplier is not a replacement for B, A, or P.

## 3. Targeting and resolution

- A reaction group contains two or three distinct tetromino piece IDs.
- The participating cells must form a connected orthogonal group. Diagonal contact never connects pieces.
- At least one participating cell must belong to the newly settled tetromino.
- Candidate search scans unreacted occupied cells belonging to the new piece, bottommost row first (largest Godot y), then leftmost column first.
- For each scanned cell, neighbor order is below, left, right.
- Search all three-piece candidates before accepting a two-piece candidate. Within each size, choose the first candidate encountered by the deterministic scan.
- A reaction may use one cell from a tetromino; it does not automatically consume every cell of that tetromino. Only the actual participating cells turn gray. This allows other unreacted cells of the newly settled piece to trigger additional reactions.
- After marking the participating cells gray, restart the entire search from the beginning.
- Gray cells remain on the board, cannot react again, and remain gray if they fall. Line clearing removes them normally.
- Processing order on settlement: place piece -> resolve all available reactions -> clear completed lines. This is the selected deterministic order for the first implementation.
- Damage is resolved before status effects. A status is applied only if its target survives reaction damage.

## 4. Reaction targeting

- Single-target reactions hit the leftmost living enemy.
- AoE reactions hit every living enemy for the same calculated reaction damage; there is no falloff by formation position.
- For an AoE reaction with an effect explicitly restricted to one target, apply that effect to the leftmost surviving enemy.
- If an AoE reaction applies a status without a single-target restriction, apply it to every enemy that survives the damage.

## 5. Status and support definitions

### Slow and Skip

Each grants one shared enemy-counter suppression token. The next relevant settlement-counter decrement is suppressed before the zero check. Slow and Skip remain distinct catalogue labels but use the same counter behavior. They do not stack additively: reapplying either while a token is pending refreshes the single pending token. A boss is immune.

### Burn

Burn deals 20% of the triggering reaction's final pre-affinity damage to its target at the end of each of the next two player-piece settlements. Burn ticks do not trigger reactions or recursively apply statuses. Reapplying Burn refreshes its two-settlement duration and replaces its tick value only if the new tick value is higher; damage instances do not add together. Burn is not a disabling effect, so boss immunity to Slow/Skip does not imply Burn immunity.

### Attack Weaken

Reduces the target's next attack damage by 25%, then expires. Reapplication refreshes the effect; reductions do not add together. It does not suppress the enemy's settlement counter.

### Healing

Healing restores a percentage of the player's maximum HP, capped at maximum HP:
- Pair reaction: 10% maximum HP.
- Triple reaction: 20% maximum HP.
- A catalogue entry marked substantial healing restores 25% maximum HP.

### Shield

A shield absorbs up to 20% of maximum player HP from the next incoming enemy attack action. Any damage exceeding the remaining shield is applied to player HP. A multi-hit sequence that belongs to one enemy attack action consumes the shield as one combined attack. A new shield while one is active refreshes its capacity to 20% maximum HP; it does not add capacity. The shield expires after absorbing an attack or at the end of the run.

## 6. Catalogue

Multipliers below are reaction-specific M values. “All” means all living enemies. “Leftmost” means the leftmost living enemy. Status is applied only after damage if the target survives.

### 6.1 Same-element reactions — two pieces

| Element | Reaction | M | Target and effect |
|---|---|---:|---|
| Water | Tidal Crush | 1.00 | Leftmost; Slow |
| Earth | Stonebreaker | 1.10 | Leftmost; Attack Weaken |
| Chaos | Entropic Rupture | 1.20 | Leftmost; Skip |
| Wind | Gale Cutter | 1.05 | Leftmost; damage only |
| Fire | Flameburst | 1.15 | Leftmost; Burn |
| Electric | Shockwave | 1.10 | Leftmost; Skip |
| Heal | Restoration | 0.70 | Leftmost; 10% player healing |

### 6.2 Same-element reactions — three pieces

| Element | Reaction | M | Target and effect |
|---|---|---:|---|
| Water | Tsunami | 1.25 | All; damage only |
| Earth | Cataclysm | 1.20 | All; damage only |
| Chaos | Reality Collapse | 1.30 | All; damage only |
| Wind | Worldstorm | 1.15 | All; damage only |
| Fire | Inferno | 1.25 | All; Burn all survivors |
| Electric | Thunderstorm | 1.20 | All; damage only |
| Heal | Divine Renewal | 0.85 | All; 20% player healing |

### 6.3 Two-element pair reactions

| Pair | Reaction | M | Target and effect |
|---|---|---:|---|
| Water + Earth | Mudslide | 1.20 | Leftmost; Slow |
| Water + Chaos | Abyssal Surge | 1.25 | Leftmost; Skip |
| Water + Wind | Tempest Tide | 0.90 | All; damage only |
| Water + Fire | Vapor | 1.15 | Leftmost; Burn |
| Water + Electric | Overload Current | 1.00 | All; damage only |
| Water + Heal | Sacred Spring | 0.80 | Leftmost; 10% healing |
| Earth + Chaos | Ruinfall | 1.30 | Leftmost; Attack Weaken |
| Earth + Wind | Dust Devil | 1.00 | All; damage only |
| Earth + Fire | Magma Burst | 1.25 | Leftmost; Burn |
| Earth + Electric | Seismic Discharge | 1.15 | All; damage only |
| Earth + Heal | Living Fortress | 0.75 | Leftmost; 10% healing and Shield |
| Chaos + Wind | Rift Cyclone | 1.20 | All; Skip all survivors |
| Chaos + Fire | Entropy Flare | 1.35 | Leftmost; Burn |
| Chaos + Electric | Paradox Surge | 1.25 | Leftmost; Skip |
| Chaos + Heal | Transmutation | 0.90 | Leftmost; 10% healing |
| Wind + Fire | Firestorm | 1.25 | All; Burn all survivors |
| Wind + Electric | Tempest Circuit | 1.15 | All; Skip all survivors |
| Wind + Heal | Zephyr Blessing | 0.85 | Leftmost; 10% healing |
| Fire + Electric | Plasma Nova | 1.35 | All; damage only |
| Fire + Heal | Phoenix Rebirth | 1.00 | Leftmost; Burn and 20% healing |
| Electric + Heal | Divine Current | 0.90 | All; 10% healing and Attack Weaken on leftmost survivor |

### 6.4 Three-distinct-element reactions

| # | Elements | Reaction | M | Target and effect |
|---:|---|---|---:|---|
| 1 | Water + Earth + Chaos | Abyssal Cataclysm | 1.55 | All; Attack Weaken all survivors |
| 2 | Water + Earth + Wind | Monsoon Rupture | 1.35 | All; Slow all survivors |
| 3 | Water + Earth + Fire | Volcanic Deluge | 1.60 | All; Burn all survivors |
| 4 | Water + Earth + Electric | Stormquake | 1.50 | All; Skip all survivors |
| 5 | Water + Earth + Heal | Sanctuary of Tides | 1.15 | Leftmost; 20% healing and Shield |
| 6 | Water + Chaos + Wind | Maelstrom Rift | 1.50 | All; Skip all survivors |
| 7 | Water + Chaos + Fire | Abyssal Inferno | 1.70 | Leftmost; Burn |
| 8 | Water + Chaos + Electric | Voidstorm | 1.65 | All; Skip all survivors |
| 9 | Water + Chaos + Heal | Abyssal Renewal | 1.20 | Leftmost; 20% healing and Attack Weaken |
| 10 | Water + Wind + Fire | Steam Tempest | 1.50 | All; Burn all survivors |
| 11 | Water + Wind + Electric | Thunder Monsoon | 1.55 | All; Skip all survivors |
| 12 | Water + Wind + Heal | Celestial Rain | 1.15 | All; 20% healing |
| 13 | Water + Fire + Electric | Plasma Eruption | 1.70 | All; Burn all survivors |
| 14 | Water + Fire + Heal | Phoenix Spring | 1.25 | Leftmost; Burn and 25% healing |
| 15 | Water + Electric + Heal | Sacred Storm | 1.25 | All; 20% healing |
| 16 | Earth + Chaos + Wind | Shattered Dimension | 1.55 | All; Attack Weaken all survivors |
| 17 | Earth + Chaos + Fire | Worldbreaker | 1.75 | Leftmost; Burn |
| 18 | Earth + Chaos + Electric | Ruin Engine | 1.65 | All; Skip all survivors |
| 19 | Earth + Chaos + Heal | Eternal Bastion | 1.20 | Leftmost; 20% healing and Shield |
| 20 | Earth + Wind + Fire | Scorched Lands | 1.50 | All; Burn all survivors |
| 21 | Earth + Wind + Electric | Thundercrag | 1.45 | All; Skip all survivors |
| 22 | Earth + Wind + Heal | Verdant Shelter | 1.15 | All; 20% healing and Shield |
| 23 | Earth + Fire + Electric | Magma Reactor | 1.70 | All; Burn all survivors |
| 24 | Earth + Fire + Heal | Phoenix Crucible | 1.30 | Leftmost; Burn and 20% healing |
| 25 | Earth + Electric + Heal | Aegis Conductor | 1.25 | All; 20% healing and Shield |
| 26 | Chaos + Wind + Fire | Apocalypse Vortex | 1.75 | All; Burn all survivors |
| 27 | Chaos + Wind + Electric | Rift Lightning | 1.65 | All; Skip all survivors |
| 28 | Chaos + Wind + Heal | Astral Rebirth | 1.25 | All; 20% healing |
| 29 | Chaos + Fire + Electric | Annihilation Core | 1.85 | Leftmost; Burn |
| 30 | Chaos + Fire + Heal | Infernal Salvation | 1.35 | Leftmost; Burn and 20% healing |
| 31 | Chaos + Electric + Heal | Divine Paradox | 1.30 | All; 20% healing and Skip on leftmost survivor |
| 32 | Wind + Fire + Electric | Solar Tempest | 1.75 | All; Burn all survivors |
| 33 | Wind + Fire + Heal | Radiant Phoenix | 1.35 | All; Burn on leftmost survivor and 20% healing |
| 34 | Wind + Electric + Heal | Heavenly Circuit | 1.30 | All; 20% healing and Shield |
| 35 | Fire + Electric + Heal | Eternal Supernova | 1.50 | All; Burn on leftmost survivor and 20% healing |

## 7. Runtime integration boundaries

The first engine implementation is intentionally limited to board-side detection and marking. Enemy HP, attack stats, status timers, healing, shields, affinity modifiers, animations, and UI feedback must be integrated in later combat work. Do not claim those effects are runtime-active merely because they are specified here.

## 8. Automated acceptance tests

At minimum, test:
- Pair adjacency and below/left/right neighbor order.
- Three-piece priority over a valid pair.
- Bottommost-first then leftmost scan order.
- Diagonal contact rejection.
- Same tetromino cells never count as two pieces.
- Repeated elements and mixed-element reaction-key normalization.
- Only selected participating cells become gray.
- A newly settled tetromino can trigger sequential reactions through different unreacted cells.
- Gray cells never react again.
- Reaction resolution precedes line clearing; line clearing removes gray cells normally.
- Existing Tetris core behavior remains unchanged.
