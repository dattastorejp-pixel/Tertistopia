### Tetris Roguelike Incremental — Project Handoff

Project owner: You Project spearhead: ChatGPT Implementation assistant: Google AI Studio Repository: `dattastorejp-pixel/Tertistopia` Project status: Concept and gameplay specification Document purpose: Preserve the decisions from this conversation so another ChatGPT session can continue without inventing or losing requirements.

### 1\. Project vision

Create a Classic Tetris + Roguelike + Incremental RPG game.

The player plays traditional Tetris while fighting enemies. Tetrominoes have elemental identities, neighboring tiles trigger elemental reactions, and clearing lines produces powerful attacks.

The game combines:

* Traditional Tetris gameplay.

* Elemental combat and reaction combinations.

* Roguelike branching maps.

* Enemies with unique abilities and elemental affinities.

* Boss encounters with multiple phases.

* Passive relics and temporary buffs.

* Permanent upgrades and unlockable content.

The intended experience is a game where Tetris skill and combat build decisions work together.

Important: This is a new project direction. Do not automatically import the previous Titty implementation or assume its existing mechanics are part of this specification.

### 2\. Project collaboration rules

These rules are mandatory.

* The user is the project owner and final decision-maker.

* ChatGPT is the project spearhead and technical/design lead.

* Google AI Studio is the implementation assistant.

* ChatGPT must prepare detailed implementation prompts for AI Studio.

* ChatGPT must review AI Studio's output against the approved specification.

* Never invent missing requirements.

* When something is unclear or has multiple interpretations, ask the user.

* Major architecture and gameplay decisions require user approval.

* Suggestions must be clearly separated from confirmed decisions.

* Never silently modify approved mechanics.

* Maintain one authoritative project specification.

* Do not start implementation until the initial design and technical foundation are sufficiently established.

### 3\. Core Tetris gameplay

### 3.1 Board

Confirmed board dimensions

### 10

Columns

### 24

Rows

240 total cells.

### 3.2 Tetromino types

Seven standard pieces:

* I

* O

* T

* S

* Z

* J

* L

### 3.3 Piece generation

Confirmed

Use true random generation.

* Each piece is independently randomized.

* All seven tetrominoes are eligible.

* Repeated pieces are possible.

* Long droughts without a particular piece are possible.

* Do not use the 7-bag randomizer.

### 3.4 Rotation

* Classic Tetris rotation.

* No modern SRS wall-kick system was approved.

* Clockwise rotation only.

### 3.5 Hold and preview

* Hold function: disabled.

* Upcoming preview: three pieces.

### 3.6 Mobile controls

Confirmed

Touchscreen controls only.

| Button    | Function               |
| --------- | ---------------------- |
| Left      | Move piece left        |
| Right     | Move piece right       |
| Rotate    | Rotate clockwise       |
| Soft Drop | Increase falling speed |
| Hard Drop | Instantly drop piece   |

No swipe gestures.

### 3.7 Falling speed

* Starting speed depends on selected difficulty.

* Upgrades can modify falling speed during a run.

* Automatic speed increases from map progression have not been approved.

### 4\. Elemental system

This is one of the most important systems in the game.

### 4.1 Seven elements and permanent assignments

I piece

### 💧

Water

O piece

### 🌍

Earth

T piece

### ✦

Chaos

S piece

### 🌪️

Wind

Z piece

### 🔥

Fire

J piece

### ⚡

Electric

L piece

### ✚

Heal

These assignments are explicitly approved.

Every tetromino type always has its own element.

### 4.2 Elemental reactions

Confirmed scope

The reaction system supports:

* One element across two pieces.

* One element across three pieces.

* Two elements across two pieces.

* Two elements across three pieces.

* Three different elements across three pieces.

Maximum reaction group:

* Three participating pieces.

* Three distinct elements.

Repeated elements count as separate pieces.

Example:

* Water + Water

* Water + Water + Water

* Water + Fire

* Water + Water + Fire

* Water + Fire + Wind

The user approved giving the reactions creative names, visual effects, damage values, and special effects.

One confirmed example:

Water + Fire = Vapor

The complete reaction catalogue has not yet been approved or created.

### 4.3 Reaction search priority

Confirmed

Use shape-aware adjacency searching.

When a tetromino settles:

* Inspect its actual occupied cells.

* Begin with the lowest occupied cells.

* Check neighboring settled tiles below.

* If no eligible reaction is found there, check left.

* Then check right.

* Continue searching for additional valid reactions.

The search must account for the actual shape and orientation of the tetromino.

Do not use a simple bounding-box search.

The user specifically selected shape-aware searching rather than a universal fixed search order.

### 4.4 Reaction persistence

Confirmed

This rule is extremely important.

When a tile participates in a reaction:

* It turns gray.

* It remains on the board.

* It cannot participate in another reaction.

* It stays gray permanently.

* Falling to a new position does not reactivate it.

* Clearing a line removes it normally.

* A line clear does not reactivate surviving gray tiles.

Example:

Before reaction

### Water

### Fire

After reaction

### Water

Reacted

### Fire

Reacted

Illustrative representation of the permanent gray state.

### 4.5 Multiple reactions

Confirmed

A newly settled piece can trigger multiple valid reactions.

Reaction resolution must be sequential:

* Find the first valid reaction.

* Calculate its damage.

* Deal damage immediately.

* Turn participating tiles gray.

* Search again.

* Continue until no eligible reactions remain.

Gray tiles are excluded from subsequent searches.

### 4.6 Reaction damage

Confirmed

The user selected a hybrid damage model.

Each reaction has:

* Its own base damage.

* Player attack-stat scaling.

* Participating tetromino power scaling.

* Reaction-specific damage multiplier.

The exact mathematical formula remains unresolved.

### 4.7 Reaction catalogue creative direction

ChatGPT has permission to propose:

* Unique reaction names.

* Special effects.

* Visual animations.

* Damage multipliers.

* Special combat effects.

* Rare and powerful combinations.

However, the entire catalogue must be presented for approval before implementation.

Do not assume a proposed reaction is finalized merely because creative freedom was granted.

### 5\. Combat system

### 5.1 Two sources of damage

The game has two distinct damage systems.

Elemental reaction damage

* Triggered immediately when pieces settle and form valid reactions.

* Uses the hybrid reaction damage formula.

* Participating tiles become permanently gray.

Line-clear damage

Line clears produce large attacks.

Confirmed line-clear multipliers

Single

### ×1.5

Double

### ×3

Triple

### ×5

Tetris

### ×10

The base damage to which these multipliers apply has not been decided.

### 5.2 Player HP

Confirmed

* Player has an independent HP pool.

* Enemies can damage player HP.

* Special enemy attacks can also affect the Tetris board.

* Player death ends the current run.

* Temporary run progression is lost.

* Permanent progression is retained.

Starting HP, healing formulas, and revival mechanics remain undecided.

### 6\. Enemy system

### 6.1 Enemy categories and attack intervals

Confirmed

Enemies count the number of newly settled tetrominoes.

| Enemy type | Pieces before attack |
| ---------- | -------------------- |
| Normal     | 5                    |
| Elite      | 4                    |
| Mini-boss  | 4                    |
| Boss       | 3                    |

Each enemy has its own independent counter.

For example, a Normal enemy and a Boss can track progress simultaneously. The Boss attacks after its own third settlement while the Normal enemy continues toward its fifth.

Counters reset individually after their respective attacks.

### 6.2 Enemy attributes

Enemies have both:

* Elemental affinities.

* Unique species abilities.

Enemy elemental interactions support:

* Resistance.

* Weakness.

* Immunity.

* Absorption.

* Special reactions.

The exact elemental affinity chart is not yet designed.

### 6.3 Enemy formation

Confirmed

The user wants a Slay the Spire-style battle presentation.

Enemy positioning:

* Normal enemies occupy the left-side positions.

* Elite enemies occupy positions toward the right.

* Mini-bosses occupy the last position.

Attacks target enemies from left to right.

When an enemy dies:

* Remaining enemies shift left.

* The formation closes the gap.

* The formation stays compact.

The confirmed default targeting priority is left to right. Normal enemies occupy the left-side positions; Elite enemies are positioned after Normal enemies; the Mini-boss occupies the final position. When an enemy dies, the remaining formation shifts left to close the gap. Boss encounters may summon Normal and Elite enemies into the formation. Targeting exceptions for individual attack types remain undefined.

### 6.4 Multiple enemies

Battle encounters can contain different numbers of enemies depending on encounter type.

The exact enemy counts and formations for Normal, Elite, Mini-boss, and Boss encounters are still pending design.

Victory requires defeating every enemy in the encounter.

### 6.5 Bosses

Confirmed

Bosses have:

* Higher HP.

* Stronger attacks.

* Unique attack patterns.

* Special abilities.

* Telegraphed attacks.

* Ability to summon Normal enemies.

* Ability to summon Elite enemies.

* Multiple HP-based phases.

Proposed phase thresholds, previously accepted:

| HP range  | Phase       |
| --------- | ----------- |
| 100%–70%  | Phase 1     |
| Below 70% | Phase 2     |
| Below 40% | Phase 3     |
| Below 15% | Final phase |

The phase-specific attacks and abilities remain to be designed.

Bosses can summon Normal and Elite enemies, but summon limits, timing, and cooldowns are undecided.

### 7\. Roguelike map and progression

### 7.1 Map structure

Confirmed

The game uses a branching map.

* Every run generates a new random map.

* The player chooses paths through the map.

* Encounters and destinations are represented as nodes.

Potential node types discussed:

* Normal battle.

* Elite battle.

* Mini-boss.

* Boss.

* Treasure.

* Shop.

* Special event.

These node types were suggestions, not individually approved.

Map dimensions, node probabilities, guaranteed encounters, and generation constraints are unresolved.

### 7.2 Difficulty

Four starting difficulties were approved:

* Easy.

* Normal.

* Hard.

* Nightmare.

Difficulty affects initial conditions, including starting falling speed.

Enemy strength scales according to both:

* Selected difficulty.

* Map depth.

The exact numerical modifiers have not been approved.

### 7.3 Permanent progression

Confirmed

Two permanent progression systems:

Permanent currency

* Earned through runs.

* Used for permanent upgrades.

Unlockable content

* New abilities.

* Characters.

* Elements.

* Equipment.

Exact currency, costs, rewards, and unlock conditions remain unresolved.

### 8\. Relic system

### 8.1 Relic behavior

Confirmed

Relics are passive.

* No manual activation.

* Relics automatically provide bonuses.

* Relics can affect combat, elemental reactions, Tetris mechanics, and player stats.

### 8.2 Inventory capacity

Maximum relic capacity

### 5 slots

1

2

3

4

5

When collecting a sixth relic:

* Display existing relics.

* Player chooses which relic to replace.

* New relic takes that slot.

* Cancelling preserves the existing inventory.

### 8.3 Rarity

Five approved tiers:

* Common.

* Uncommon.

* Rare.

* Epic.

* Legendary.

### 8.4 Duplicate relics

Confirmed

Duplicates combine into a stronger upgraded version.

* The existing relic becomes stronger.

* The duplicate does not consume an additional slot.

* Upgrade levels and scaling remain undecided.

### 8.5 Persistence

Relics are temporary run equipment.

When the run ends:

* All relics are lost.

* They do not carry over to the next run.

* Every new run begins with an empty relic inventory.

Boss victories grant a powerful unique relic and permanent progression currency, plus ordinary run rewards.

The exact boss relic catalogue remains unapproved.

### 9\. Node-clear buffs

### 9.1 Reward selection

Confirmed

After clearing a node:

* Generate three random buff options.

* Display them.

* Player chooses one.

* Apply the selected buff.

### 9.2 Duration

* Buffs last until the current run ends.

* Buffs do not carry over into new runs.

### 9.3 Stacking

Confirmed

Buffs stack additively.

Example:

* First selection: +10% attack.

* Second selection: +10% attack.

* Total: +20% attack.

No diminishing returns.

### 9.4 Approved buff categories

| Category  | Status              |
| --------- | ------------------- |
| Offense   | Approved            |
| Defense   | Approved            |
| Tetris    | Excluded            |
| Elemental | Approved            |
| Economy   | Approved            |

The node-clear buff pool includes Offense, Defense, Elemental, and Economy. Tetris-specific buffs are explicitly excluded. The player receives three random buff choices after clearing a node and selects one. Buffs last until the run ends and duplicate buffs stack additively without diminishing returns.

Whether a buff can have a drawback remains unresolved and is the next unanswered question.

### 10\. Incremental progression

The incremental aspect is part of the project's core identity, but its detailed design has not yet been established.

Confirmed:

* Permanent currency.

* Permanent upgrades.

* Unlockable content.

* Run-specific buffs.

* Temporary relics.

Still unresolved:

* Permanent upgrade tree structure.

* Currency names and types.

* Upgrade costs.

* Whether upgrades have levels or branching paths.

* Whether there are idle or offline progression mechanics.

* Whether resource production continues outside battles.

Do not assume this is an idle game simply because it is incremental.

### 11\. Battle-scene design direction

The user approved a Slay the Spire-inspired enemy presentation.

The intended battle scene must accommodate:

* Tetris board (10 × 24).

* Active tetromino.

* Three upcoming tetromino previews.

* Mobile controls.

* Player HP.

* Multiple enemies in formation.

* Individual enemy HP.

* Enemy elemental affinities.

* Enemy attack counters.

* Enemy intent and telegraphed boss attacks.

* Elemental reaction feedback.

* Line-clear attack feedback.

* Relic inventory (five slots).

* Player buffs and combat information.

These are requirements derived from the approved gameplay systems.

However, the exact battle-screen layout, UI dimensions, animation timing, camera arrangement, and visual art direction have not been decided.

No card-based combat system has been approved. Slay the Spire is a reference for enemy presentation and map style, not permission to introduce cards.

### 12\. Game loop

The following is a conceptual summary of the confirmed systems, not a finalized implementation sequence.

```mermaid

flowchart TD
    A[Start New Run] --> B[Select Difficulty]
    B --> C[Generate Random Branching Map]
    C --> D[Choose Node]
    D --> E[Enter Battle]
    E --> F[Play Tetris]
    F --> G[Piece Settles]
    G --> H[Search Elemental Reactions]
    H --> I[Deal Reaction Damage]
    I --> J[Update Enemy Counters]
    J --> K[Resolve Line Clear]
    K --> L[Deal Line-Clear Damage]
    L --> M{All Enemies Defeated?}
    M -->|No| F
    M -->|Yes| N[Clear Node]
    N --> O[Choose 1 of 3 Buffs]
    O --> P[Continue Map]
    P --> D
    E --> Q{Player HP Zero?}
    Q -->|Yes| R[End Run]
    R --> S[Retain Permanent Progress]
    S --> A
```

Important unresolved sequencing detail: We have not explicitly finalized exactly when enemy attacks resolve relative to line-clear damage, reaction animations, and rewards. This must be clarified before implementing the combat controller.

### 13\. Confirmed versus unresolved decisions

The following table is the authoritative boundary for future development.

| System                                 | Current state                |
| -------------------------------------- | ---------------------------- |
| Game concept                           | Confirmed                    |
| 10 × 24 board                          | Confirmed                    |
| Seven tetromino types                  | Confirmed                    |
| Seven elemental assignments            | Confirmed                    |
| True random pieces                     | Confirmed                    |
| Classic rotation                       | Confirmed                    |
| No Hold                                | Confirmed                    |
| Three-piece preview                    | Confirmed                    |
| Touchscreen controls                   | Confirmed                    |
| Elemental reactions up to three pieces | Confirmed                    |
| Shape-aware reaction search            | Confirmed                    |
| Permanent gray reacted tiles           | Confirmed                    |
| Immediate reaction damage              | Confirmed                    |
| Sequential reaction resolution         | Confirmed                    |
| Hybrid reaction damage                 | Confirmed                    |
| Line-clear multipliers                 | Confirmed                    |
| Player HP and death                    | Confirmed                    |
| Independent enemy counters             | Confirmed                    |
| Enemy elemental affinities             | Confirmed                    |
| Boss phases                            | Confirmed                    |
| Random branching map                   | Confirmed                    |
| Four difficulty levels                 | Confirmed                    |
| Permanent progression                  | Confirmed                    |
| Five passive relic slots               | Confirmed                    |
| Duplicate relic upgrades               | Confirmed                    |
| Three-choice node buffs                | Confirmed                    |
| Additive buff stacking                 | Confirmed                    |
| Buff drawbacks                         | Unresolved                   |
| Reaction catalogue                     | Awaiting design and approval |
| Exact reaction formula                 | Unresolved                   |
| Enemy affinity chart                   | Unresolved                   |
| Enemy roster                           | Unresolved                   |
| Map generation rules                   | Unresolved                   |
| Boss attack patterns                   | Unresolved                   |
| Relic catalogue                        | Unresolved                   |
| Permanent upgrade tree                 | Unresolved                   |
| Incremental/offline mechanics          | Unresolved                   |
| Exact battle UI                        | Unresolved                   |
| Technical engine and architecture      | Unresolved                   |

### 14\. Implementation status

New game implementation

Not started

| Area                        | Status      |
| --------------------------- | ----------- |
| Game source code            | Not started |
| Battle scenes               | Not started |
| Tetris board                | Not started |
| Elemental engine            | Not started |
| Enemy system                | Not started |
| Map generator               | Not started |
| Relic system                | Not started |
| Buff system                 | Not started |
| Save system                 | Not started |
| Android build               | Not started |
| AI Studio foundation prompt | Not created |

There is no verified new-project implementation to hand off.

### 14.1 GitHub status

Repository: [dattastorejp-pixel/Tertistopia](https://github.com/dattastorejp-pixel/Tertistopia)

Previously inspected:

* Default branch: `main`.

* This handoff document is maintained in the `dattastorejp-pixel/Tertistopia` repository.

* The project remains at concept/specification stage; no implementation status is claimed here.

Do not import or treat code from the separate Titty repository as implementation of this project.

### 15\. Known limitations and restrictions

Future ChatGPT sessions must observe these rules:

* Never overwrite or reset `main`.

* Never delete the previous game's assets or source code.

* Never assume the old game's battle system is suitable for the new design.

* Never invent missing elemental reactions.

* Never change the approved piece-element mapping.

* Never reactivate gray tiles.

* Never allow already-reacted tiles to participate in additional reactions.

* Never silently change line-clear multipliers.

* Never change enemy settlement counters without approval.

* Never introduce cards simply because Slay the Spire is a reference.

* Never introduce unapproved mechanics to fill design gaps.

* Never claim that AI Studio code is correct without reviewing and testing it.

### 16\. Recommended next tasks

These are recommendations, not approved changes.

* Finish buff design

    Answer whether buffs can have drawbacks.

* Create the Elemental Reaction Codex

    Design all eligible combinations, names, effects, and damage scaling. Present them for approval.

* Define the combat damage formula

    Establish base damage, player scaling, tetromino power, reaction multipliers, and line-clear damage.

* Complete enemy design

    Design elemental affinities, species, abilities, and enemy attack patterns.

* Complete the run economy

    Define currency, permanent upgrades, incremental progression, and unlocks.

* Finalize battle UI and game loop

    Establish the exact combat sequence and interface.

* Choose the technical foundation

    Decide engine, rendering approach, project architecture, and mobile build requirements.

* Prepare the AI Studio foundation prompt

    Generate the approved specification and architecture instructions only after the necessary design questions are resolved.

### 17\. Instructions for the next ChatGPT session

The next session should begin by reading this handoff and treating it as the project's current specification.

Do not restart the questioning process for decisions already recorded here.

The next unanswered question is:

Should buffs have drawbacks?

The user's last pending choice was:

* Yes, buffs may have trade-offs.

* No, buffs must always be beneficial.

After resolving that question, continue with the reaction catalogue.

The next session should not immediately write code or create a generic AI Studio prompt. Continue the design process first.

### Final project principle

The user defines the vision. ChatGPT directs the project. AI Studio implements approved instructions.

Nothing becomes a finalized feature simply because it sounds like a good idea.

Every significant decision must be traceable to the user's approval.

Conversation handoff complete

This handoff is preserved in this conversation only. It has not yet been committed to GitHub as WHAT_WE_DID.md.
