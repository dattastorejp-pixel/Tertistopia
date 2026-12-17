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
* Passive relics, Tetris equipment, and temporary buffs.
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

| Button | Function |
| --- | --- |
| Left | Move piece left |
| Right | Move piece right |
| Rotate | Rotate clockwise |
| Soft Drop | Increase falling speed |
| Hard Drop | Instantly drop piece |

No swipe gestures.

### 3.7 Falling speed

* Starting speed depends on selected difficulty.
* Upgrades can modify falling speed during a run.
* Automatic speed increases from map progression have not been approved.

### 4\. Elemental system

This is one of the most important systems in the game.

### 4.1 Seven elements and permanent assignments

| Tetromino | Element |
| --- | --- |
| I | 💧 Water |
| O | 🌍 Earth |
| T | ✦ Chaos |
| S | 🌪️ Wind |
| Z | 🔥 Fire |
| J | ⚡ Electric |
| L | ✚ Heal |

These assignments are explicitly approved. Every tetromino type always has its own element.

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
* Repeated elements count as separate pieces.

Examples:

* Water + Water
* Water + Water + Water
* Water + Fire
* Water + Water + Fire
* Water + Fire + Wind

The user approved giving the reactions creative names, visual effects, damage values, and special effects.

One confirmed example: Water + Fire = Vapor.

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

The search must account for the actual shape and orientation of the tetromino. Do not use a simple bounding-box search.

### 4.4 Reaction persistence

Confirmed

When a tile participates in a reaction:

* It turns gray.
* It remains on the board.
* It cannot participate in another reaction.
* It stays gray permanently.
* Falling to a new position does not reactivate it.
* Clearing a line removes it normally.
* A line clear does not reactivate surviving gray tiles.

### 4.5 Multiple reactions

Confirmed

A newly settled piece can trigger multiple valid reactions. Reaction resolution must be sequential:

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

ChatGPT has permission to propose unique reaction names, special effects, visual animations, damage multipliers, special combat effects, and rare/powerful combinations. However, the entire catalogue must be presented for approval before implementation. Do not assume a proposed reaction is finalized merely because creative freedom was granted.

### 5\. Combat system

### 5.1 Two sources of damage

The game has two distinct damage systems.

Elemental reaction damage:

* Triggered immediately when pieces settle and form valid reactions.
* Uses the hybrid reaction damage formula.
* Participating tiles become permanently gray.

Line-clear damage:

Line clears produce large attacks.

Confirmed line-clear multipliers:

| Clear | Multiplier |
| --- | ---: |
| Single | ×1.5 |
| Double | ×3 |
| Triple | ×5 |
| Tetris | ×10 |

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
| --- | ---: |
| Normal | 5 |
| Elite | 4 |
| Mini-boss | 4 |
| Boss | 3 |

Each enemy has its own independent counter. For example, a Normal enemy and a Boss can track progress simultaneously. The Boss attacks after its own third settlement while the Normal enemy continues toward its fifth. Counters reset individually after their respective attacks.

### 6.2 Enemy attributes

Enemies have both:

* Elemental affinities.
* Unique species abilities.

Enemy elemental interactions support:

* Resistance.
* Weakness.
* Immunity.
* Absorption.
* Special reactions.The exact elemental affinity chart is not yet designed.

### 6.3 Enemy formation and targeting

Confirmed

The user wants a Slay the Spire-style enemy presentation and left-to-right targeting.

* Normal enemies occupy the left-side positions.
* Elite enemies are positioned toward the right, after Normal enemies.
* Mini-bosses occupy the final position.
* Attacks target enemies from left to right.
* When an enemy dies, remaining enemies shift left to close the gap.
* The formation stays compact.
* Boss encounters may summon Normal and Elite enemies into the formation.

Targeting exceptions for individual attack types remain undefined. Do not infer manual target selection; the confirmed default is left-to-right targeting.

### 6.4 Multiple enemies and victory

Battle encounters can contain different numbers of enemies depending on encounter type. Exact enemy counts and formations for Normal, Elite, Mini-boss, and Boss encounters are still pending design.

Victory requires defeating every enemy in the encounter. A node is not cleared while any encounter enemy remains alive.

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

Approved proposed phase thresholds:

| HP range | Phase |
| --- | --- |
| 100%–70% | Phase 1 |
| Below 70% | Phase 2 |
| Below 40% | Phase 3 |
| Below 15% | Final phase |

The phase-specific attacks and abilities remain to be designed. Boss summon limits, timing, and cooldowns are undecided.

### 7\. Roguelike map and progression

### 7.1 Map structure

Confirmed: the game uses a branching map.

* Every run generates a new random map.
* The player chooses paths through the map.
* Encounters and destinations are represented as nodes.

Potential node types discussed include Normal battle, Elite battle, Mini-boss, Boss, Treasure, Shop, and Special event. These node types were suggestions, not individually approved as a complete node catalogue.

Map dimensions, node probabilities, guaranteed encounters, and generation constraints are unresolved.

### 7.2 Difficulty

Four starting difficulties were approved:

* Easy
* Normal
* Hard
* Nightmare

Difficulty affects initial conditions, including starting falling speed. Enemy strength scales according to both selected difficulty and map depth. Exact numerical modifiers have not been approved.

### 7.3 Permanent progression

Confirmed:

* Permanent currency earned through runs.
* Permanent upgrades purchased outside runs.
* Unlockable content, including additional character classes.

Exact currency, costs, rewards, and unlock conditions remain unresolved. Permanent upgrades are not sold in run shops.

### 8\. Player character and classes

Confirmed platform and presentation:

* Target platform: Android mobile.
* Orientation: Landscape.
* The player is represented by a visible customizable character on the left side of the battle scene.
* Player classes are selectable.
* The player starts with several available classes; additional classes unlock through permanent progression.
* Classes have both different passive bonuses and unique gameplay mechanics.
* Class mechanics may change interactions with Tetris, elemental reactions, or combat.
* All classes can use every weapon; however, conventional weapons have been removed from the design. Tetris itself is the core combat weapon. Do not reintroduce conventional weapons.

The starting class count, class names, visuals, passives, unique mechanics, and unlock requirements remain to be designed and approved.

### 9\. Battle-scene visual direction

Confirmed visual layout:

* Full-screen battle-scene background.
* Player character on the left.
* Tetris board in the middle.
* Enemies on the right.
* Tetris board is semi-transparent, with a target opacity of approximately 50–60%.
* The background remains visible through the board, while the grid and colored blocks remain readable.
* The battle scene is a unified composition, not separate left/right gameplay panels.

The scene must accommodate the 10 × 24 board, active tetromino, three upcoming previews, touchscreen controls, player HP, multiple enemies, individual enemy HP, enemy affinities, enemy attack counters, enemy intent, boss telegraphs, reaction/line-clear feedback, relics, Tetris Equipment, and buffs.

Exact UI dimensions, art direction, camera arrangement, and animation timing remain unresolved.

### 10\. Relic system

### 10.1 Relic behavior

Confirmed

Relics are passive:

* No manual activation.
* Relics automatically provide bonuses.
* Relics can affect combat, elemental reactions, Tetris mechanics, and player stats.

### 10.2 Equipped capacity and backpack

There are 5 equipped Relic slots.

Relics also have their own separate limited-capacity backpack. Backpack capacity starts limited and can be expanded through permanent progression. Relic storage and Tetris Equipment storage do not share a capacity.

Equipped items do not consume backpack capacity. Equipment can be swapped at any time outside combat, but never during combat.

If backpack storage is full when a new item is received, the player must make room by discarding/replacing an item. Temporary overflow is permitted during post-combat reward processing only; it must be resolved before reward processing is finished.

### 10.3 Rarity

Five approved tiers:

* Common
* Uncommon
* Rare
* Epic
* Legendary

### 10.4 Duplicate Relics and star upgrades

Identical Relics combine into a stronger version. The same star-upgrade rules apply to Relics and Tetris Equipment:

* 0★ + 0★ = 1★
* 1★ + 1★ = 2★
* 2★ + 2★ = 3★
* 3★ + 3★ = 4★
* Continue by combining two copies at the same star level.

Star upgrades only scale the numerical value of the item's existing buff. They do not add new abilities or effects and do not change rarity.

Example numerical scaling for an existing buff:

| Star | Example value |
| --- | ---: |
| 0★ | 5 |
| 1★ | 10 |
| 2★ | 20 |
| 3★ | 40 |
| 4★ | 80 |
| 5★ | 160 |

Each star doubles the previous numerical value. This is an example scaling sequence; individual equipment values and balance still require design.

Combination eligibility:

* Same item name.
* Same equipment type.
* Same star level.

No gold is required. Rarity is independent of star level; the user specified same name and type as the identity rule, not a rarity-upgrade rule.

### 10.5 Persistence

Relics are temporary run equipment. When the run ends, all Relics are lost and every new run begins with an empty Relic inventory. They do not become permanent collection items.

Boss victories grant a powerful unique Relic and permanent progression currency, plus ordinary run rewards. The exact boss Relic catalogue remains unapproved.

### 11\. Tetris Equipment system

Conventional weapons are removed. Tetris itself is the player's core weapon. Tetris Equipment is a separate passive equipment category that modifies existing Tetris combat behavior, such as piece attacks, elemental reactions, and line-clear damage. It is not a conventional weapon.

### 11.1 Equipped capacity and backpack

* 5 equipped Tetris Equipment slots.
* Separate limited-capacity Tetris Equipment backpack.
* Backpack capacity can be expanded through permanent progression.
* Relic and Tetris Equipment storage capacities are independent.
* Equipment can be swapped at any time outside combat, never during combat.
* Equipped items must be unequipped before selling or dismantling.

### 11.2 Rarity and star upgrades

Tetris Equipment uses the same five rarity tiers as Relics: Common, Uncommon, Rare, Epic, Legendary.

It uses the same duplicate-combination and star-scaling rules described in Section 10.4. Star upgrades only scale the numerical value of existing buffs. No new effects or abilities are added by star level.

### 11.3 Acquisition

Tetris Equipment can be obtained through:

* Enemy drops/rewards.
* Shops.
* Node-clear equipment rewards.

### 11.4 Duplicate processing and timing

Duplicates automatically combine, including when the existing item is equipped, but combining never happens during combat.

Immediately after combat ends, process each equipment reward individually:

1. Receive the next item.
2. Check equipped items and backpack for eligible duplicates.
3. Automatically combine matching items; repeat until no more eligible combinations exist.
4. Check the relevant backpack capacity.
5. If capacity is exceeded, require the player to discard or replace an item.
6. Convert discarded items into gold.
7. Continue to the next reward.

Temporary backpack overflow is allowed while rewards are being processed. It must be resolved after duplicate combining and before reward processing is completed.

### 11.5 Discarding and dismantling

* Discarded Relics and Tetris Equipment convert into gold.
* Players can voluntarily dismantle items in their backpack for gold, even when storage is not full.
* Equipped items cannot be dismantled or sold directly; they must first be unequipped.
* Gold value depends on rarity and star level; exact conversion values remain to be balanced.

### 12\. Equipment reward rules

Relic and Tetris Equipment reward pools are always separate. Never mix the two categories in a single three-item selection.

When a category reward is offered:

* Present 3 different item names.
* The player chooses 1.
* The three choices must not contain duplicate item names.
* Already-owned equipment may appear; duplicates are useful for star upgrades.
* Each category has an independent Skip button.
* Skipping converts that category's reward into gold compensation.
* The player may accept one category and skip the other.

### 12.1 Skip compensation

Skipped reward compensation is the arithmetic average of the current shop prices of all three offered items:

`Compensation = ceil((Price1 + Price2 + Price3) / 3)`

Always round up to the next whole gold. Calculate Relic and Tetris Equipment compensation independently.

### 12.2 Encounter reward rules

| Encounter | Relic reward | Tetris Equipment reward |
| --- | --- | --- |
| Normal | Random chance; if awarded, choose 1 of 3 | Random chance; if awarded, choose 1 of 3 |
| Elite | Random chance; if awarded, choose 1 of 3 | Random chance; if awarded, choose 1 of 3 |
| Mini-boss | Guaranteed 1 of 3, at least one Epic+ | Guaranteed 1 of 3, at least one Epic+ |
| Boss | Guaranteed 1 of 3, at least one Legendary | Guaranteed 1 of 3, at least one Legendary |

For Normal and Elite encounters, if equipment is awarded, the game randomly selects exactly one category (Relic OR Tetris Equipment) for that reward event. Do not let the player choose the category. Normal and Elite encounters do not guarantee equipment.

Mini-bosses and Bosses each award both categories independently: one Relic selection and one Tetris Equipment selection. The player chooses one item from each selection or independently skips either category.

Equipment rarity generally improves with map depth. Rarity must never be randomly downgraded. Exact drop probabilities and depth curves remain unresolved.

### 13\. Node-clear buffs

### 13.1 Reward selection

After clearing a node:

* Generate three random buff options.
* Display all three.
* Player chooses one.
* Apply the selected buff.

### 13.2 Duration and stacking

* Buffs last until the current run ends.
* Buffs do not carry over into new runs.
* Duplicate buffs stack additively, with no diminishing returns.
* Example: +10% attack selected twice = +20% attack.

### 13.3 Approved buff categories

| Category | Status |
| --- | --- |
| Offense | Approved |
| Defense | Approved |
| Tetris | Excluded || Elemental | Approved |
| Economy | Approved |
The node-clear buff pool includes Offense, Defense, Elemental, and Economy. Tetris-specific buffs are explicitly excluded.

### 13.4 Buff drawbacks

Confirmed: buffs may include trade-offs/drawbacks. Both the benefit and drawback remain for the entire run and disappear when the run ends.

Examples discussed as illustrative only:

* +30% attack damage, −10% maximum HP.
* +25% elemental reaction damage, −15% healing received.
* +20% gold rewards, enemies deal +10% damage.

These examples are not finalized buff definitions.

### 13.5 Buff rerolls

* Player may spend gold to reroll.
* A reroll replaces all three buff choices, not just one.
* Rerolls can be repeated if the player can afford them.
* Reroll cost increases after each reroll on the same node.
* The exact starting cost and increase formula remain unresolved.

### 14\. Gold and run economy

Gold is earned from both enemy victories and node-clear rewards.

Gold is used for:

* Buff rerolls.
* Run shop purchases.
* Other approved run-economy uses.

Permanent progression upgrades are handled outside runs and are not sold in run shops.

### 15\. Shops

### 15.1 Shop node and shop type

There is one generic Shop node type. When generated/visited, it randomly becomes either:

* Relic Shop, or
* Tetris Equipment Shop.

A single visit never sells both categories. Shop probability stays consistent throughout the map; it does not increase with map depth.

### 15.2 Inventory

* Each shop displays 5 unique item names.
* Relic Shops display Relics only.
* Tetris Equipment Shops display Tetris Equipment only.
* No duplicate item names in the displayed inventory.
* Inventory is newly randomized every time the player enters a shop.
* Shop nodes cannot be revisited after the player leaves.
* No permanent progression upgrades are sold in shops.

### 15.3 Purchasing

* Unlimited purchases are allowed as long as the player can afford them and has room in the relevant backpack (or resolves overflow as required).
* An item can be purchased repeatedly while it remains available in the shop; there is no per-item purchase limit.
* A shop visit is one-time; leaving permanently closes that shop node.
* Shop prices depend on item rarity, star level, and map depth.
* Exact pricing formula remains unresolved.

### 15.4 Selling

Both shop types buy both equipment categories:

* Relic Shop sells Relics, but buys Relics and Tetris Equipment.
* Tetris Equipment Shop sells Tetris Equipment, but buys Relics and Tetris Equipment.
* Equipped items must be unequipped before selling.
* Shop sale price is 50% of the item's current shop purchase price.
* Current purchase price is based on rarity, star level, and map depth.

### 16\. Incremental progression

The incremental aspect is part of the project's core identity, but its detailed design has not yet been established.

Confirmed:

* Permanent currency.
* Permanent upgrades.
* Unlockable content, including additional classes.
* Run-specific buffs.
* Temporary Relics and Tetris Equipment.

Still unresolved:

* Permanent upgrade tree structure.
* Currency names and types.
* Upgrade costs.
* Whether upgrades have levels or branching paths.
* Whether there are idle or offline progression mechanics.
* Whether resource production continues outside battles.

Do not assume this is an idle game simply because it is incremental.

### 17\. Game loop

The following is a conceptual summary, not a finalized implementation sequence.

```mermaid
flowchart TD
    A[Start New Run] --> B[Select Difficulty and Class]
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
    N --> O[Resolve Rewards and Equipment]
    O --> P[Choose 1 of 3 Node Buffs]
    P --> Q[Continue Map]
    Q --> D
    E --> R{Player HP Zero?}
    R -->|Yes| S[End Run]
    S --> T[Retain Permanent Progress]
    T --> A
```

Important unresolved sequencing detail: We have not explicitly finalized exactly when enemy attacks resolve relative to line-clear damage, reaction animations, and rewards. This must be clarified before implementing the combat controller.

### 18\. Confirmed versus unresolved decisions

The following table is the authoritative boundary for future development. New decisions in this handoff supersede any conflicting earlier notes in this file.

| System | Current state |
| --- | --- |
| Game concept | Confirmed |
| Android mobile target | Confirmed |
| Landscape orientation | Confirmed |
| Battle scene: player left, board center, enemies right | Confirmed |
| Semi-transparent board, target 50–60% opacity | Confirmed |
| Customizable player character | Confirmed |
| Several starting classes, others unlocked permanently | Confirmed |
| Class passive bonuses and unique mechanics | Confirmed |
| All classes can use all weapons; conventional weapons removed | Confirmed |
| 10 × 24 board | Confirmed |
| Seven tetromino types and element assignments | Confirmed |
| True random pieces | Confirmed |
| Classic rotation | Confirmed |
| No Hold | Confirmed |
| Three-piece preview | Confirmed |
| Touchscreen controls | Confirmed |
| Elemental reactions up to three pieces | Confirmed |
| Shape-aware reaction search | Confirmed |
| Permanent gray reacted tiles | Confirmed |
| Immediate reaction damage | Confirmed |
| Sequential reaction resolution | Confirmed |
| Hybrid reaction damage | Confirmed |
| Line-clear multipliers | Confirmed |
| Player HP and death | Confirmed |
| Independent enemy counters | Confirmed |
| Enemy elemental affinities and species abilities | Confirmed |
| Full enemy elemental interactions | Confirmed |
| Left-to-right enemy formation and targeting | Confirmed |
| Enemy formation shifts left after a death | Confirmed |
| Boss summons Normal and Elite enemies | Confirmed |
| Boss phases and proposed thresholds | Confirmed |
| Four difficulty levels | Confirmed |
| Enemy scaling by difficulty and map depth | Confirmed |
| Five passive Relic slots | Confirmed |
| Five Tetris Equipment slots | Confirmed |
| Separate limited expandable backpacks | Confirmed |
| Equipment swapping outside combat only | Confirmed |
| Five rarity tiers for both equipment categories | Confirmed |
| Duplicate combination by name/type/star | Confirmed |
| Star upgrades double existing buff numbers | Confirmed |
| No gold cost for star upgrades | Confirmed |
| Auto-combine after combat, before capacity check | Confirmed |
| Temporary reward-processing overflow, then resolve | Confirmed |
| Discard/dismantle for gold | Confirmed |
| Three-choice equipment reward selections | Confirmed |
| Separate Relic and Tetris Equipment reward pools | Confirmed |
| Normal/Elite random chance of one equipment category | Confirmed |
| Mini-boss guarantees both categories, Epic+ | Confirmed |
| Boss guarantees both categories, Legendary | Confirmed |
| Independent reward skip buttons | Confirmed |
| Skip compensation = average of 3 item prices, rounded up | Confirmed |
| Map-depth rarity progression, no random downgrade | Confirmed |
| Four node-buff categories (Offense/Defense/Elemental/Economy) | Confirmed |
| Tetris excluded from node-clear buff categories | Confirmed |
| Buffs can have full-run drawbacks | Confirmed |
| Additive buff stacking | Confirmed |
| Reroll all three buff choices for increasing gold cost | Confirmed |
| Gold from enemy victories and node clears | Confirmed |
| Generic Shop node randomly becomes one shop category | Confirmed |
| Five unique items per shop inventory | Confirmed |
| Shop refreshes each entry; shops cannot be revisited | Confirmed |
| Unlimited purchases/repeated purchases while available | Confirmed |
| Both shop types buy both equipment categories | Confirmed |
| Shop selling price = 50% current purchase price | Confirmed |
| Permanent upgrades outside run shops | Confirmed |
| Reaction catalogue | Awaiting design and approval |
| Exact reaction formula | Unresolved |
| Enemy affinity chart | Unresolved |
| Enemy roster and encounter counts | Unresolved |
| Boss attack patterns and summon limits | Unresolved |
| Exact buff catalogue and trade-off values | Unresolved |
| Buff reroll starting cost and scaling | Unresolved |
| Equipment catalogues | Unresolved |
| Backpack starting capacities and expansion costs | Unresolved |
| Equipment star buff values per item | Unresolved |
| Equipment shop pricing formula and gold conversion values | Unresolved |
| Equipment drop probabilities and map-depth curves | Unresolved |
| Permanent upgrade tree | Unresolved |
| Incremental/offline mechanics | Unresolved |
| Exact battle UI and art direction | Partially specified; details unresolved |
| Exact combat turn/attack resolution sequence | Unresolved |
| Technical engine and architecture | Confirmed: native Godot 4.x; Android landscape target |

### 19\. Implementation status

New game implementation: Foundation started; no gameplay systems implemented.

| Area | Status |
| --- | --- |
| Native Godot project foundation | Created; runtime validation pending (see Section 29) |
| Battle scenes | Not started |
| Tetris board | First playable prototype implemented on feature branch; runtime validation pending |
| Elemental engine | Not started |
| Enemy system | Not started |
| Map generator | Not started |
| Relic system | Not started |
| Tetris Equipment system | Not started |
| Buff system | Not started |
| Shop and economy systems | Not started |
| Save system | Not started |
| Android build | Not started |
| AI Studio foundation prompt | Not created |

There is no verified new-project implementation to hand off.

### 19.1 GitHub status

Repository: [dattastorejp-pixel/Tertistopia](https://github.com/dattastorejp-pixel/Tertistopia)

* Default branch previously inspected: `main`.
* This handoff document is maintained in this repository.
* The project remains at concept/specification stage; no implementation status is claimed here.
* Do not import or treat code from the separate Titty repository as implementation of this project.

### 20\. Known limitations and restrictions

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
* Never reintroduce conventional weapons; Tetris itself is the core weapon.
* Never introduce unapproved mechanics to fill design gaps.
* Never claim that AI Studio code is correct without reviewing and testing it.

### 21\. Recommended next tasks

These are recommendations, not approved changes.

* Create the Elemental Reaction Codex: design all eligible combinations, names, effects, and damage scaling. Present them for approval.
* Define the combat damage formula: establish base damage, player scaling, tetromino power, reaction multipliers, and line-clear damage.
* Complete enemy design: design elemental affinities, species, abilities, encounter counts, and enemy attack patterns.
* Complete buff design: propose the individual buff catalogue, numerical values, and trade-offs.
* Complete equipment design: define Relic and Tetris Equipment catalogues, individual buff values, star scaling, and rarity distribution.
* Define the run economy: establish gold values, reroll pricing, equipment pricing, sell/dismantle conversion, and permanent progression.
* Finalize backpack capacities and permanent expansion costs.
* Finalize battle UI and combat sequence.
* Choose the technical foundation: decide engine, rendering approach, project architecture, and Android build requirements.
* Prepare the AI Studio foundation prompt only after the necessary design questions are resolved.

### 22\. Instructions for the next ChatGPT session

The next session should begin by reading this handoff and treating it as the project's current specification.

Do not restart the questioning process for decisions already recorded here.

The most recent conversation completed the shop/equipment design and then moved to the next unresolved question: whether shops should sell healing items. The user has not answered that question yet.

The next session should ask:

Should shops sell healing?

1. Yes — shops can sell HP recovery items.
2. No — healing comes only from gameplay, rewards, or other non-shop sources.

Do not immediately write code or create a generic AI Studio prompt. Continue the design process first.
### Final project principle
The user defines the vision. ChatGPT directs the project. AI Studio implements approved instructions.

Nothing becomes a finalized feature simply because it sounds like a good idea. Every significant decision must be traceable to the user's approval.

Conversation handoff updated

---

## 23. Combat feedback and enemy presentation — confirmed addendum (2026-12-15)

### 23.1 Line-clear feedback

* Single, Double, and Triple clears use the standard line-clear animation.
* Tetris (four-line) clears receive a dramatic special visual effect beyond the standard animation.
* Each clear size has its own sound effect: Single, Double, Triple, and Tetris.
* Do not add escalating special visual effects to Single, Double, or Triple clears; the dramatic special treatment is reserved for Tetris.

### 23.2 Floating combat numbers

* All damage dealt to enemies displays floating damage numbers above the affected enemy, regardless of damage source.
* Critical hits use larger, visually distinctive damage numbers.
* Player healing displays green floating numbers above the player.
* Damage taken by the player displays red floating numbers above the player.
* Enemy healing displays green floating numbers above the healed enemy.
* Enemy critical hits against the player use larger red damage numbers plus a distinct impact effect.
* Ordinary enemy damage does not cause an enemy flash; damage numbers are the hit feedback.

### 23.3 Enemy attack intent and counters

* Enemy attacks are not telegraphed in advance. Do not add attack-warning icons, previews, or intent callouts.
* Each enemy's attack counter remains visible and shows the number of settled tetrominoes remaining before its next attack.
* The established intervals remain: Normal 5, Elite 4, Mini-boss 4, Boss 3 settled pieces.
* After an attack, that enemy's counter resets to its normal interval.
* Counters remain visible while an enemy is disabled.
* A disabled enemy's counter pauses; settled pieces do not decrement it during the disabling effect.
* If the counter reaches zero while disabled, it remains at zero and the enemy attacks immediately when the disabling effect ends.
* A paused counter retains its normal appearance; do not recolor or animate it to indicate the pause.

### 23.4 Disabling effects

* Disabling effects do not stack additively. When a new disabling effect is applied to an already-disabled enemy, use the longer remaining duration; do not add durations together.
* Main bosses are completely immune to disabling effects.
* Normal, Elite, and Mini-boss enemies receive normal disabling durations; Mini-bosses have no special resistance.
* Do not display status icons or duration counters above disabled enemies. Communicate the effect through animation and appearance only.
* Distinct appearances are required: for example, frozen enemies have an icy coating/frost treatment, and stunned enemies have circling stars. Other disabling effects should have matching visual treatments.
* Use one shared recovery animation for all disabling effects.
* Do not show a separate expiration notification; the recovery animation communicates that the effect ended.

### 23.5 Enemy defeat and introductions

* Every enemy category has its own defeat animation: Normal, Elite, Mini-boss, and Boss.
* Defeated enemies leave no corpse or lingering remains; they disappear after the defeat animation.
* Bosses use the standard battle victory screen after their defeat animation; no additional cinematic victory sequence.
* Boss encounters show a prominent introduction with the boss's name and title. The approved presentation also includes a dedicated boss arena and unique boss music.
* Mini-bosses show only their name and HP bar; no title/cinematic introduction.
* Elite enemies keep their normal enemy names and receive an Elite indicator; do not invent separate Elite names.
* Elite enemies have enhanced armor, elemental effects, and a more imposing visual appearance.
* Elite enemies gain additional abilities compared with their normal counterparts. Their additional ability combinations are randomized between encounters and are revealed during combat, not previewed before combat.

## 24. Gold economy — confirmed addendum (2026-12-15)

* Gold is the run currency; it is separate from permanent progression currency.
* Normal enemy base gold rewards vary by enemy type.
* Elite enemies award more gold than Normal enemies.
* Mini-bosses award substantially more gold than Elite enemies.
* Main bosses award guaranteed gold in addition to their boss-specific rewards.
* Base gold rewards may scale with map depth and difficulty. Gold does not receive a consecutive-victory/streak bonus.
* Certain Relics and Tetris Equipment can increase gold earned. Applicable gold bonuses stack multiplicatively, with no predefined maximum stacking cap. Example: +10% and +20% combine to +32%.
* Gold bonuses apply to all gold reward sources, including enemy drops and Mini-boss/Boss rewards, as well as other eligible reward gold.
* Gold bonuses do not affect proceeds from selling or dismantling equipment/items.
* Reward presentation shows Base Gold, Bonus Gold, and Total Gold Earned. Do not show a per-Relic/per-Equipment source breakdown.
* Gold balance changes use an animated counter. Gold bonus activation also gets a brief gold sparkle/bonus effect.
* Use one consistent gold-reward animation regardless of reward size.
* Show only the current gold balance; do not add a separate running total of gold earned during the current run.

## 25. Permanent currency and Meta Upgrade system — confirmed addendum (2026-12-15)

### 25.1 Currency separation and earning

* Permanent currency is distinct from run Gold and survives death, run reset, and run abandonment.
* Permanent currency is used for Meta Upgrades; it cannot be substituted with run Gold.
* Permanent currency is earned from both enemy/Boss rewards and run milestones, including reaching progression milestones and completing runs.
* Permanent currency acquisition can be improved through Meta Upgrades. Do not assume Relics or Tetris Equipment automatically modify permanent-currency rewards.

### 25.2 Overall tree architecture

* The Meta Upgrade system is a large, Path of Exile-inspired passive-skill-tree map/canvas, not a simple list.
* The player unlocks a paid Central Hub first. The Central Hub unlock is a one-time purchase.
* The Central Hub contains major upgrades. Every Central Hub upgrade is a one-time purchase with a substantial, major effect; there are no repeatable Central Hub levels.
* The Central Hub has a limited, deliberately selected collection of major upgrades. All Central Hub major upgrades can eventually be purchased; they are not mutually exclusive.
* The Central Hub includes four large Grand Keystone/final nodes. Each is a gateway into one of four independent upgrade branches.
* The four Grand Keystone paths use sequential prerequisite progression: a player must unlock the previous node in a path before purchasing the next node and reaching that path's Grand Keystone. Do not require a separate cross-branch prerequisite path.
* The Central Hub also contains smaller final nodes for medium-priority major upgrades that remain within the Central Hub and do not lead into an external branch.
* The four external branches do not connect to one another. Each branch is a separate tree/section entered from its corresponding Grand Keystone. Branch prerequisites and paths are internal to that branch.
* The Central Hub is the shared access/root area; it is not a network of links connecting the four independent branches to each other.

### 25.3 Branch progression and specialization

* Branch upgrades are smaller in scale and more specialized than Central Hub major upgrades.
* Some branch upgrades are single-purchase; others are repeatable with increasing costs and diminishing returns. No universal maximum level is imposed unless a specific upgrade defines one.
* Branches have meaningful exclusive specialization choices. A branch-defining milestone can lock out competing paths/upgrades within that branch; specialization does not become permanent before that milestone.
* Ordinary upgrades and repeatable upgrades are non-refundable.
* A branch-defining upgrade that closes/locks a competing branch/path is refundable for 100% of its purchase cost.
* Refunding such a branch-defining upgrade automatically refunds all dependent upgrades in that locked path/branch, also at 100%, and restores access to the competing path. Independent upgrades are unaffected.
* Do not add a specialization-consequence preview before the player commits; the player discovers the restriction after choosing the exclusive upgrade.

### 25.4 Visual design and navigation

* Present the Central Hub and four independent branches on one large navigable map/canvas. Support pinch-to-zoom and drag-to-pan.
* Each branch has its own thematic name, unique color palette, dedicated emblem, distinct node artwork, and its own static themed background environment.
* Branch backgrounds are static, not animated.
* The Central Hub uses a distinctive magical core, but no dedicated emblem; use a generic core symbol/design.
* Unlocked paths glow and animate as connections become available; locked paths remain dim.
* Newly unlocked nodes receive an unlock animation that highlights the node and its connection.
* Purchasing an upgrade has a separate purchase/activation animation. Exclusive branch purchases use the standard purchase animation, not an extra dramatic commitment animation.
* Refunding a branch-defining upgrade has no special animation; currency and node states update immediately.

### 25.5 Node information and purchasing UX

* Do not add a tree search function; players navigate manually.
* Keep node labels/details off the map unless a node is selected. Selecting a node opens a detailed information panel with its description, effects, current level, next-level cost, unlock requirements, and purchase action; show a refund action only when eligible.
* The panel shows before-and-after stat comparisons. Improvements are green, decreases are red, and unchanged values are neutral.
* The panel closes when the player navigates away from the selected node; selecting another node opens a fresh panel.
* The purchase button remains clickable even when the player lacks sufficient permanent currency. Clicking it shows an Insufficient Currency warning only; do not show the shortfall amount.
* Successful purchases immediately deduct currency without a confirmation prompt. Animate the permanent-currency balance decreasing.
* Show only the current permanent-currency balance. Do not show lifetime currency spent.

## 26. Updates to earlier handoff statements

The decisions above supersede conflicting earlier statements in this document:

* Enemy attacks are not telegraphed; remove the earlier Boss telegraph requirement in Section 6.5 and any telegraph/intent UI requirement in Section 9.
* The permanent progression tree is no longer unresolved; use the approved Central Hub plus four independent branch structure in Section 25.
* Permanent currency and Meta Upgrade earning/progression rules are specified in Section 25; retain exact costs, node names, numerical effects, and branch themes as design work still to be created and approved.
* The next-session instruction in Section 22 referring to the shop-healing question is stale. Continue from the Meta Upgrade tree design instead; do not restart already answered questions.

### 26.1 Next design question

The most recent unanswered question is whether the four Grand Keystone paths should have the same number of prerequisite nodes or different lengths depending on the branch:

1. Same number of prerequisite nodes for all four paths.
2. Different path lengths depending on the branch.

Do not assume an answer. Ask the user before finalizing this detail.



## 27. Handoff integrity note — session review (2026-12-15)

This session reviewed the current `Handoff.md` and confirmed that it is the authoritative source of truth for **Tertistopia: the Classic Tetris + Roguelike + Incremental RPG project**.

### 27.1 Project-boundary correction

A previous assistant response mistakenly mixed in gameplay details from a different project. Those details are **not Tertistopia requirements** and must not be copied into this document, implementation prompts, code, or future design discussions.

In particular, do not import the unrelated game's:
* 4×4 auto-combat board and perimeter enemy movement.
* Backpack/deck shuffle-and-placement combat loop.
* Automatic combat with no player-facing Spin action.
* Three-card between-wave reward selection.
* Card devour, sacrifice, merge, transformation, or rebirth mechanics.

These are explicitly excluded from Tertistopia unless the user independently proposes and approves a specific mechanic for this project. Tertistopia's approved core is the Tetris-based design documented in Sections 1–26.

### 27.2 What changed in this session

* No new Tertistopia gameplay, balance, progression, or technical implementation decisions were approved.
* No game source code, scenes, assets, or project configuration were changed.
* This handoff-integrity note is the only intended repository change from this session.
* The existing confirmed decisions and unresolved items in this document remain in force.

### 27.3 Continuation point

Continue from the latest valid design state in Section 26.1. The question about whether the four Grand Keystone paths should have equal or different prerequisite lengths remains unresolved; do not choose an answer on the user's behalf. Do not repeat questions already answered elsewhere in this handoff.


## 28. Repository implementation audit and continuation state — 2026-12-15

### 28.1 Repository baseline inspected

The repository currently contains a React/Vite/TypeScript/Express web workbench. It is not yet a standalone, playable Godot project.

- `src/App.tsx` implements a browser-based preview/simulator, embedded-file browser and downloader, AI GDScript prompt interface, and Android export guide. Its scene transitions and console messages are simulated in React; this is not the Godot runtime.
- `src/godotProject.ts` stores nine Godot project files as strings for ZIP export: project configuration, a main-menu scene/controller, three placeholder scenes (game, Meta Upgrade, settings), a shared placeholder controller, audio bus resource, and icon.
- The embedded main menu has Start, Meta Upgrade, Settings, and Exit actions. The game and Meta Upgrade scenes are placeholders, not implementations of their specified systems.
- `server.ts` runs the Express/Vite web app and a Gemini-backed GDScript text-generation endpoint. It is not a game runtime or game backend.
- The Android export guide is instructional only. No APK or successful Android export has been verified.

No actual Tertistopia gameplay implementation was found in this baseline: no Tetris board/active-piece engine, collision or rotation logic, elemental reaction resolver, combat/damage engine, enemy state/AI, roguelike map, run economy, equipment/relic/buff systems, Meta Upgrade tree, or game save system.

### 28.2 Git continuation state

- A clean development branch, `feature/tertistopia-foundation`, was created directly from the current `main` commit `c91c9ad1196e9e95ee5cef441013e753e230908`.
- At creation, this branch was identical to `main`; no existing commits were discarded or rewritten.
- The older `feature/native-godot-meta-upgrade-foundation` branch was left untouched. It was previously confirmed to be five commits behind `main` with no unique commits.
- `main` has not been modified by this work.

### 28.3 Technical decision status

The technical engine and architecture remain unresolved in the authoritative design record (see Sections 18–21). A previous discussion was understood to favor a native Godot Android game, but that choice is not recorded as an approved decision in this handoff. Treat native Godot as a candidate direction to reconcile with the user, not as silently finalized architecture. Do not begin an irreversible project restructuring or claim a verified Godot project until this is resolved.

### 28.4 Work completed in this audit

- Read the complete current handoff before continuing.
- Inspected the actual repository source and embedded Godot starter files.
- Created the clean development branch described in Section 28.2.
- No gameplay, balance, or architecture decisions were added.
- No game source, scenes, assets, or project configuration were changed.
- No build, Godot editor validation, or Android export was run; these are not claimed as verified.

### 28.5 Next implementation gate

Resolve and record the engine/project-delivery direction before replacing the current web workbench or creating a new native project structure. Once approved, establish a real, importable project foundation and verify it with the chosen engine's tooling. Continue to preserve every unresolved gameplay decision, including the Grand Keystone prerequisite path lengths in Section 26.1.


## 29. Native Godot engine decision and foundation milestone — 2026-12-15

### 29.1 Confirmed engine decision

The user explicitly approved **Godot 4.x** as the engine for Tertistopia. The target remains Android mobile in landscape orientation. This resolves the technical-engine question previously marked unresolved in Sections 18, 20, and 21. It does not approve any new gameplay, balance, progression, or content decisions.

### 29.2 Foundation implementation approach

- Keep the native Godot project in a dedicated `godot/` directory at repository root. The existing React/Vite workbench is retained separately for now; it is not the game runtime.
- Use Godot 4.3-compatible project files to align with the existing starter material. This is an implementation baseline, not a requirement to remain permanently pinned to 4.3.
- Use a lightweight native scene structure with a main menu and navigable placeholder shells for Gameplay, Meta Upgrade, and Settings. Placeholder screens must clearly state that their systems are not implemented.
- Use a shared placeholder-screen controller and basic scene navigation. Do not add combat, Tetris, economy, upgrade effects, save persistence, or other unapproved systems in this foundation milestone.
- Use Godot's Compatibility renderer as a conservative Android-friendly initial renderer choice. Revisit only if a demonstrated feature or performance requirement needs another renderer.
- Preserve the approved 1280×720 landscape composition baseline and use Control anchors/containers for responsive UI layout.

### 29.3 Implementation boundary

This milestone establishes an importable project structure and navigation shell only. It does not claim that the game is playable, that Android export is configured or verified, or that any gameplay system is implemented. The detailed battle scene layout and every gameplay rule in Sections 1–26 remain authoritative. Do not fabricate Meta Upgrade node names, branch themes, path lengths, costs, or effects.

### 29.4 Repository status

- Work is performed on `feature/tertistopia-foundation` only.
- `main` remains untouched.
- Created the `godot/` project directory with `project.godot`, a main menu, Gameplay/Meta Upgrade/Settings placeholder scenes, shared navigation scripts, icon, README, and Godot cache/export ignore rules.
- The existing React/Vite workbench is retained; no destructive migration or deletion was performed.
- Static source checks passed for the main-scene path, landscape/viewport configuration, renderer setting, scene script references, and controller node paths (14/14 checks).
- A Godot executable is not available in the current environment. The project has not yet been opened/imported in the Godot editor or run; runtime and Android export validation remain pending.


## 30. Core Tetris board and piece prototype — 2026-12-15

### 30.1 Implemented on `feature/tertistopia-foundation`

The first Tetris gameplay prototype is now present in the native Godot project:

- A 10-column × 24-row board model.
- All seven standard tetromino definitions (I, O, T, S, Z, J, L), each occupying four cells.
- The approved permanent element identity is attached to each tetromino and stored on locked board tiles: I/Water, O/Earth, T/Chaos, S/Wind, Z/Fire, J/Electric, L/Heal.
- Each upcoming piece is drawn independently and uniformly from the seven piece types. This is true random, not a 7-bag.
- Three upcoming pieces are maintained in the preview queue.
- Left/right movement, clockwise rotation, gravity stepping, soft drop, and hard drop.
- Collision checks against board bounds and settled tiles.
- Piece locking and completed-row removal.
- Touchscreen UI buttons; no swipe controls or Hold function.
- The Start menu now opens the Tetris prototype scene. The Meta Upgrade menu label remains exactly **Meta Upgrade**.
- A headless GDScript test script was added at `godot/tests/test_tetris_core.gd`.

### 30.2 Conservative prototype conventions — not final design approvals

To make the first board prototype testable without silently settling open design questions, the following are implementation placeholders:

- Pieces spawn at local origin `(3, 0)` in the 4×4 piece matrix.
- Rotation uses a clockwise 4×4 matrix transform and is accepted only when the rotated piece fits at the same position. No SRS wall kicks or other wall-kick behavior are implemented.
- The O piece does not visually rotate.
- A blocked spawn ends the prototype session.
- The initial element color palette is temporary visual styling.
- Gravity defaults to 1.0 seconds and held soft drop to 0.08 seconds for this prototype only. These are not approved difficulty/balance values; difficulty selection and final falling-speed values remain unresolved.

These conventions must be revisited if later design decisions specify different spawn, rotation, top-out, or speed behavior.

### 30.3 Explicitly not implemented

- Elemental reaction detection, sequential reaction resolution, permanent gray reacted tiles, and reaction damage.
- Line-clear combat damage or the approved line-clear multipliers.
- Player/enemy combat, enemy settlement counters, enemy attacks, HP, or battle layout.
- Difficulty selection, class selection, roguelike maps, and run progression.
- Meta Upgrade content, costs, effects, or persistence.

Line clears currently remove completed rows only; they do not cause combat damage. The prototype is not yet the complete battle scene.

### 30.4 Validation status

- Source-level checks are being performed against the approved board dimensions, tetromino definitions, element mapping, queue length, control bindings, scene paths, and line-clear implementation.
- The headless GDScript test script is included, but it has **not** been executed in this environment because a Godot executable is unavailable.
- No Godot editor import, runtime play test, Android export, APK build, or device test is claimed.
- `main` remains untouched. All implementation changes are on `feature/tertistopia-foundation`.


## 31. Main menu title alignment and hard-drop landing preview — 2026-12-15

### 31.1 Main menu layout
- The main menu's content hierarchy was corrected so the title, subtitle, and menu buttons are children of one centered vertical content group.
- The **TETRISTOPIA** title and menu group are now centered together in the screen instead of splitting the title content and buttons into separate children of the CenterContainer.
- Updated the main-menu controller's button node paths to match the corrected scene hierarchy.
- The Meta Upgrade button text remains exactly **Meta Upgrade**.
### 31.2 Active-piece landing ghost

- Added a live landing-position calculation for the active tetromino. It projects the current piece straight down using the same board collision rules as hard drop.
- The gameplay scene draws a translucent, outlined ghost piece at that landing position, behind the active piece.
- The ghost position updates whenever the active piece moves, rotates, or descends because the session redraw signal is already used for those changes.
- The ghost is only drawn separately when the projected landing position differs from the active piece's current position.
- The projection does not move or lock the active piece; it is visual guidance only. Hard drop continues to use the existing movement/collision path.

### 31.3 Tests and validation status

- Extended `godot/tests/test_tetris_core.gd` to assert that the ghost landing position is valid and that the same piece cannot move one row farther down from the projected landing position. The check is repeated after a horizontal move.
- Updated `godot/README.md` to describe the centered menu and ghost preview.
- Source-level checks are performed after the edits. The Godot executable remains unavailable in the current environment, so the GDScript test, editor import, runtime rendering, and Android export have not been executed or verified.
- All changes are on `feature/tertistopia-foundation`; `main` remains untouched.
## 32. Touchscreen control layout adjustment — 2026-12-15

### 32.1 Implemented control placement

The gameplay touchscreen buttons are arranged by function across the bottom of the landscape screen:

- **Left** and **Right** are grouped on the far-left side.
- **Soft Drop** and **Hard Drop** are grouped beneath the Tetris board in the center.
- **Rotate** is placed on the far-right side.

The button labels, input handlers, and gameplay behavior are unchanged. This is a layout-only adjustment; it does not alter any Tetris rules or controls.

### 32.2 Validation status

- Checked the scene's five button rectangles for the intended left/center/right grouping and non-overlapping horizontal positions.
- Updated the Godot README and this handoff to record the layout.
- Godot runtime/editor validation remains pending because a Godot executable is unavailable in the current environment.
- All changes remain on `feature/tertistopia-foundation`; `main` remains untouched.


## 33. Session handoff and current continuation point — 2026-12-15

### 33.1 Latest confirmed UI implementation

The latest requested UI changes are implemented on `feature/tertistopia-foundation`:

- Main menu: the TETRISTOPIA title, subtitle, and menu buttons share one vertically and horizontally centered content group. The main-menu controller node paths were updated to match the new scene hierarchy.
- Gameplay touchscreen layout: LEFT and RIGHT are on the far-left; SOFT DROP and HARD DROP are grouped beneath the board in the center; ROTATE is on the far-right. The five controls retain their existing labels, signals, and gameplay behavior.
- Hard-drop landing ghost: the active tetromino's projected landing position is calculated with board collision checks and drawn as a translucent outlined ghost behind the active piece. It updates with the active piece and does not itself move or lock the piece.
- The main menu still uses the exact label **Meta Upgrade**.
- `godot/README.md` describes the current implemented and unimplemented scope.

The latest inspected scene coordinates are:
- LEFT: x=110–205
- RIGHT: x=220–315
- SOFT DROP: x=500–630
- HARD DROP: x=645–785
- ROTATE: x=1040–1160
All five controls use y=650–704 in the 1280×720 reference layout.

### 33.2 Actual project status

The native Godot project is a first playable Tetris board prototype, not the complete Tertistopia game.

Implemented in the development branch:
- Native Godot 4.x project foundation under `godot/`; the root React/Vite app remains a separate workbench, not the game runtime.
- Main-menu navigation into the Tetris gameplay scene.
- 10×24 board, seven standard tetrominoes, approved permanent element identity mapping, independent true-random piece draws (not 7-bag), three-piece preview, movement, clockwise in-place rotation, gravity, soft/hard drop, collision, locking, and line clearing.
- Five touchscreen controls in the latest requested left/center/right arrangement.
- Live ghost landing preview.
- Headless GDScript test source at `godot/tests/test_tetris_core.gd`.

Not implemented:
- Elemental reaction detection/catalogue/resolution, gray reacted tiles, reaction damage, and visual reaction effects.
- Line-clear combat damage and the approved ×1.5/×3/×5/×10 multipliers.
- Player HP, enemies, independent settlement counters, enemy attacks/affinities, boss phases/summons, and the complete battle composition.
- Difficulty selection and final difficulty-specific falling speeds.
- Classes, branching roguelike map, node rewards, buffs, shops, gold/economy, relics, Tetris Equipment, and run progression.
- Meta Upgrade tree content, costs, effects, saving, and persistence.
- Android export/signing/APK/device validation.

### 33.3 Validation and repository state

- Static/source-level checks were performed for the board, pieces, menu hierarchy, ghost projection, test assertions, and touchscreen layout. These checks are not a substitute for running Godot.
- The Godot executable was unavailable in the previous implementation environment. The headless test, Godot editor import, actual runtime UI, and Android export have **not** been executed or verified.
- The latest development-branch versions of `Handoff.md`, `godot/scenes/tetris_game.tscn`, and `godot/README.md` were fetched from GitHub after the UI changes to verify their contents.
- All implementation work remains on `feature/tertistopia-foundation`. Do not merge into or casually modify `main`.
- Do not assume a commit/push is verified unless the GitHub result and a subsequent fetch/compare confirm it.

### 33.4 Immediate next task — runtime validation before expanding gameplay

Do not immediately start implementing another gameplay system. First validate the existing native project in a real Godot 4.x environment:

1. Fetch/pull the latest `feature/tertistopia-foundation` branch.
2. Import `godot/project.godot` in Godot 4.x and resolve any import/parser errors.
3. Run the headless core test using the README command: `godot --headless --path godot --script res://tests/test_tetris_core.gd`.
4. Run the game and inspect the centered main menu, Start navigation, 10×24 board, all seven pieces, movement/rotation/drop, three-piece preview, line clears, ghost landing projection, and five touchscreen buttons.
5. Check the touchscreen positions at the intended 1280×720 landscape reference size and on a narrower Android aspect ratio. Fix responsive clipping/overlap if found without changing the requested left/center/right grouping.
6. Report exact errors and test results. Update this handoff with any verified fixes. Do not claim runtime validation until it has actually been performed.

After runtime validation, the next substantial gameplay design/implementation milestone should be the elemental reaction system. Before implementing it, reconcile the approved reaction scope and shape-aware/sequential reaction rules in Sections 4.2–4.7 with the still-unapproved full reaction catalogue, damage formula, reaction-specific effects, and visual feedback. Present any proposed catalogue/formula for user approval before treating it as confirmed or implementing it. Keep reaction work separate from enemy combat integration until its contracts are clear.

### 33.5 Unresolved design decisions that remain open

- Section 26.1: whether the four Grand Keystone paths use equal or different prerequisite lengths remains unanswered. Do not guess.
- The complete elemental reaction catalogue, names/effects/multipliers, and exact hybrid damage formula remain unapproved.
- Final rotation/wall-kick and spawn/top-out behavior remain unconfirmed; current in-place rotation and spawn convention are prototype implementation choices only.
- Difficulty-specific starting gravity and final speed progression values remain unresolved.
- All other unresolved gameplay, balance, content, economy, and Meta Upgrade details remain governed by their original sections. Do not silently convert proposals into confirmed requirements.

### 33.6 Instructions to the next ChatGPT session

Treat this entire `Handoff.md` as the authoritative Tertistopia specification and read it before making changes. Inspect the actual current branch source; do not assume documentation means a feature works. Continue from `feature/tertistopia-foundation`, preserve the current implementation and all confirmed decisions, keep proposals/unresolved items clearly labelled, and update this handoff after significant changes. Do not import mechanics or progression from any other game project. The user authorizes routine technical decisions but must approve major design/architecture decisions. Do not start a rewrite or merge to `main`.

## 34. Authority and design reconciliation update — 2026-12-16

This section records later user-confirmed rulings and supersedes conflicting or stale statements in earlier sections. Earlier material is retained as project history; where it conflicts with this section, this section controls.

### 34.1 Project authority and AI collaboration

- The user and ChatGPT are the final decision-makers and maintainers of the authoritative Tertistopia project files.
- The user owns the project vision and approves major design decisions. ChatGPT is the technical/design collaborator responsible for auditing consistency, maintaining the handoff, and preparing implementation guidance.
- Other AI tools, including DeepSeek, may research, audit, brainstorm, and draft proposals. Their output is not authoritative and does not become an approved project decision until reviewed and approved by the user and ChatGPT.
- No other AI tool is authorized to edit project files, commit changes, or make final design decisions on the user's behalf.
- Keep confirmed decisions, implemented behavior, proposals, and unresolved questions clearly distinguished. Never describe a proposal as implemented or approved merely because it appears in an AI-generated document.
- The user normally copies approved content into GitHub. ChatGPT may publish a change directly only when the user explicitly asks it to do so.

### 34.2 Engine and current implementation status

- Godot 4.x is the approved engine for the native Android landscape game, as recorded in Section 29.1.
- The native Godot project under `godot/` is the game project. The root React/Vite application remains a separate workbench and is not the game runtime.
- Sections 28.1, 28.3, and 28.5 describe an earlier audit state from before the Godot decision and foundation work. Their statements that the project is not yet a Godot project or that the engine remains unresolved are superseded by Sections 29–33.
- The current implementation remains a Tetris board prototype, not the complete game. Preserve the implementation and continue with the runtime-validation gate in Section 33.4 before adding another gameplay system.
- No Godot runtime test, editor import, Android export, APK build, or device test is verified by this reconciliation update.

### 34.3 Approved elemental-reaction rulings

The following rulings were explicitly approved by the user and now supplement Sections 4.2–4.7:

1. **Repeated-element triples:** A valid three-piece reaction may contain either X+X+Y or X+Y+Y. The doubled element does not change which two-element pair reaction is selected. For example, Water+Water+Fire and Water+Fire+Fire both represent the same Water/Fire pair reaction. This rule does not itself approve a reaction name, effect, or multiplier.
2. **Scan order:** Search actual occupied cells of the newly settled tetromino, not its bounding box. Scan bottommost occupied cells first; within the same row, scan leftmost first. Godot grid row indices increase downward, so bottommost means the greatest row index, and leftmost means the smallest column index.
3. **Candidate size priority:** Prefer a valid three-piece group over a two-piece group. The user has not approved additional candidate tie-break rules beyond the scan order and this group-size priority.
4. **Participating-piece power:** The participating-piece contribution is 0.05 per participating piece: 0.10 for a pair and 0.15 for a triple. This approves the per-piece contribution only; the complete hybrid damage equation and its interaction with attack stats and reaction multipliers remain unresolved.
5. **Slow and Skip:** Each effect suppresses one relevant enemy settlement-counter decrement. Apply the suppression before the decrement/zero check so the protected settlement does not cause an attack. Do not implement this as an increment after the counter has already reached zero or reset. Stacking multiple instances remains unresolved.
6. **Damage and status order:** Resolve reaction damage first. Apply the reaction's status effect only if the target survives that damage.
7. **Shield:** Shield protects the player from the next enemy attack. Exact consumption behavior for multi-hit attacks or attacks composed of multiple damage events remains to be specified if needed.
8. **Sequential search:** After each reaction is resolved and its participating tiles are marked gray, restart the complete reaction search from the beginning. Gray tiles are excluded from later reactions and remain gray as specified in Section 4.4.
9. **Triple catalogue scope:** There are 35 possible three-element selections from the seven-element set (the complete three-element combination list). This approves the catalogue's combination coverage only; it does not approve proposed names, damage values, multipliers, status effects, or enemy interactions.

The existing neighbor-check order in Section 4.3 remains below, then left, then right for each scanned cell. Reaction resolution remains sequential, with participating tiles grayed before the next full search.

### 34.4 Reaction decisions that remain unresolved

Do not silently finalize any of the following:

- The complete reaction damage equation, including the exact roles and order of base damage, player attack stat, participating-piece contribution, and reaction multiplier.
- Reaction names, individual catalogue effects, damage multipliers, status durations, status stacking, and visual effects.
- The default target for reaction damage. Section 6.3's left-to-right enemy attack targeting does not by itself establish a reaction-targeting rule.
- Secondary tie-breaks when multiple candidates remain after applying group-size priority and the approved scan order.
- Exact interaction of reaction resolution with line-clear processing. Do not cite nonexistent Sections 27.16 or 27.17 as authority; those section references are not present in the inspected development-branch handoff.
- Whether and how Shield is consumed by multi-hit or compound enemy attacks.
- Stacking behavior for multiple Slow or Skip effects.

### 34.5 Enemy attack presentation correction

- Section 23.3 is the controlling rule: ordinary enemy attacks are not telegraphed. Do not add attack-warning icons, attack previews, intent indicators, or boss telegraphs.
- The conflicting references to telegraphed attacks in Section 6.5 and to enemy intent/boss telegraphs in Section 9 are superseded. Bosses may still have multiple HP-based phases, unique attack patterns, and summons, but those attacks are not presented through telegraph UI.
- Keep enemy settlement counters visible and follow the counter timing, pause, and disabled-state rules in Section 23.3.
- Section 6.2 establishes that enemies may have elemental affinities and species abilities, but the exact affinity chart and individual enemy interactions remain unresolved. Do not present a proposed affinity chart as confirmed.

### 34.6 The Weave / Meta Upgrade path-length decision

The user supplied the following Meta Upgrade structure in the later design material. This resolves the earlier question in Sections 27.3 and 33.5 about equal versus different Grand Keystone prerequisite lengths:

| Branch | Theme | Grand Keystone prerequisite length |
| --- | --- | ---: |
| Tides | Water / Earth; survival | 2 |
| Tempest | Wind / Electric; speed and loop | 2 |
| Ember | Fire / Chaos; offense and reactions | 3 |
| Verdant | Heal / Economy; growth and meta | 4 |

Additional supplied structure:

- The central Aether Core hub contains approximately 44 nodes.
- The four branches are independent, with no cross-branch connections.
- Approximate post-keystone branch sizes are Tides 54 nodes, Tempest 54, Ember 60, and Verdant 64.
- The Grand Keystone nodes are Tidal Core, Storm Heart, Ember Soul, and Verdant Bloom respectively.
- Existing Section 25 rules for the tree presentation, independent branches, refundable exclusive forks, dependent-node refunds, and diminishing returns remain in force unless later revised.
- These structural details do not finalize exact node costs, unlock prices, every node effect, or balance values; those remain subject to review.

The statements in Sections 27.3, 26.1, and 33.5 that the Grand Keystone prerequisite lengths are unanswered are superseded by this section.

### 34.7 Document reconciliation and continuation rules

- Preserve the historical implementation record in Sections 28–33. Do not rewrite history or imply that later design approvals were implemented in the Godot prototype.
- When an older section conflicts with this update, use the later confirmed ruling here and retain the older wording only as historical context.
- Do not treat the separate progression or reaction drafts as approved in their entirety. Only the specific rulings recorded above are approved; all other proposed material remains subject to review.
- The next implementation task remains the runtime-validation procedure in Section 33.4. Once that is complete, continue reaction-system design from the approved rulings above, presenting unresolved mechanics and proposed catalogue content for approval before implementation.
- Keep `main` untouched unless the user separately authorizes a merge or change there. Continue development on `feature/tertistopia-foundation`.

## 34.8 Reaction adjacency, deterministic resolution, and target selection — 2026-12-16

The user explicitly approved the following additional elemental-reaction rules. These rulings supplement Section 34.3 and supersede conflicting unresolved statements in Section 34.4.

1. **Edge-only adjacency:** Reaction pieces connect only through orthogonal edge adjacency. Diagonal contact does not count as adjacency.
2. **Deterministic candidate selection:** Apply the approved three-piece-over-two-piece priority and the established bottommost-first, then leftmost scan order. Resolve the first valid reaction group found; after resolving it, restart the complete reaction search from the beginning. Do not add a separate element-order tie-break.
3. **Single-target reaction targeting:** A reaction that is not defined as area-of-effect (AoE) affects one living enemy at a time. Select the leftmost living enemy first, proceeding left to right for subsequent single-target effects/target selections.
4. **AoE reaction targeting:** A reaction explicitly defined as AoE may affect multiple enemies. Its exact area, damage distribution, and individual effects remain subject to the approved reaction catalogue and balance rules.

These rules establish target order and the distinction between single-target and AoE reactions; they do not approve individual reaction names, effects, damage values, or multipliers. The previous Section 34.4 statements that the reaction default target and secondary candidate tie-breaks are unresolved are superseded by this section.


## 35. First Android Godot runtime validation — 2026-12-16

The user opened the native project in Godot on an Android device and manually ran the Tetris gameplay scene. The following results are **user-reported device observations**, not automated test results:

### 35.1 Verified manually on Android

- The project opens in Godot and the Tetris gameplay scene runs.
- Left and Right movement work.
- Clockwise rotation works.
- Soft Drop and Hard Drop work.
- Pieces lock into the board.
- A completed horizontal line clears.
- Remaining blocks above a cleared line fall downward correctly under normal Tetris line-clear behavior.
- When the board can no longer accept a new piece, the **“BOARD BLOCKED”** message appears.
- The user can press Back and start another game successfully.

These checks establish a first successful manual runtime validation of the current Tetris prototype on the user's Android Godot environment. They do not establish that every piece/spawn edge case, aspect ratio, or device configuration has been tested.

### 35.2 Still not verified

- The automated/headless GDScript test at `godot/tests/test_tetris_core.gd` has not been run.
- Android export, APK generation/signing, and installation as a standalone exported app have not been tested.
- Runtime behavior on other screen sizes/aspect ratios has not been checked.
- No elemental reaction or combat systems were tested; they remain unimplemented as described in Section 33.2.

### 35.3 Continuation

- The immediate editor/runtime smoke test on the user's Android device is now passed for the behaviors listed in 35.1.
- Preserve the existing foundation. Do not treat this manual smoke test as a substitute for the automated test or Android export/device-release validation.
- Next, continue validation with the three-piece preview, ghost landing preview, all seven tetromino types, and gameplay layout/readability on the user's device. Record any issues before changing code.
- Continue on `feature/tertistopia-foundation`; do not merge to or modify `main` without separate authorization.

## 36. Additional Android Tetris preview and tetromino validation — 2026-12-16

The user continued manual gameplay validation on the same Android Godot environment. The following are **user-reported device observations**, not automated test results.

### 36.1 Verified manually on Android

- The three-upcoming-piece preview displays correctly.
- The ghost landing block/preview shows the projected landing position correctly.
- The user observed all seven standard tetromino types during gameplay: I, O, T, S, Z, J, and L.

### 36.2 Validation scope and remaining checks

- These observations extend the manual runtime smoke test recorded in Section 35.
- The checks confirm that the preview and ghost are visible and that all seven piece types appeared; they do not constitute exhaustive testing of every spawn position, rotation state, or random sequence.
- Touchscreen control responsiveness/accidental-press behavior under extended gameplay and layout/readability across different landscape aspect ratios remain to be checked.
- The automated/headless GDScript test, Android export/APK generation and signing, and standalone exported-app validation remain unverified.
- Elemental reactions and combat remain unimplemented and were not part of this test.

### 36.3 Continuation

- Record the three-piece preview, ghost landing preview, and all seven tetromino appearances as manually passed on the user's Android device.
- Continue with touchscreen responsiveness and landscape layout/readability checks before expanding gameplay systems.
- Keep development on `feature/tertistopia-foundation`; do not merge to or modify `main` without separate authorization.

### 36.4 Touchscreen multitouch validation — 2026-12-16

The user completed additional manual touchscreen checks on the Android device. These are **user-reported device observations**, not automated test results.

- Holding Left or Right while tapping Rotate works; the piece can move horizontally and rotate during the same interaction.
- Holding Soft Drop while using Left/Right works.
- Hard Drop behaves as expected in Tetris: it immediately drops and locks the current piece. Once the next piece appears, the controls respond normally; no freeze or lingering input lock was observed.
- The tested combinations behaved normally. No multitouch control issue was reported.

This completes the current manual touchscreen responsiveness/multitouch checks. It does not verify every possible simultaneous input combination, device, or screen aspect ratio. The remaining unverified items listed in Section 36.2—including automated/headless testing, Android export/APK validation, and other landscape aspect ratios—remain outstanding.


## 37. Elemental reaction specification and first detection-engine implementation — 2026-12-16

### 37.1 Design authority and catalogue

The user delegated authority to ChatGPT to make all elemental-reaction design and balancing decisions. The 70-entry catalogue and detailed rules are recorded in `godot/docs/elemental_reaction_spec.md`. The catalogue is a design specification, not playtested balance and not a claim that combat effects are all implemented.

The specification defines:
- 7 two-piece same-element reactions.
- 7 three-piece same-element reactions.
- 21 two-piece mixed-element reactions.
- 35 three-piece, three-distinct-element reactions.
- Mixed triples with exactly two distinct elements reuse the corresponding pair reaction; the three-piece power factor still applies.
- Two-piece base damage B=10; three-piece base damage B=15.
- Attack multiplier A=1+(attack bonus percent/100).
- Participating-piece factor P=1+(0.05*N).
- Final reaction damage D=floor(B*A*P*M).
- Catalogue-specific multipliers, target types, Burn, Slow, Skip, Attack Weaken, healing, and Shield behavior are specified in the catalogue document.
- Reaction resolution occurs after placement and before line clearing.
- Only selected participating cells become gray; unused cells from the same tetromino may participate in later sequential reactions.

These are delegated design decisions and are marked unplaytested. They supersede earlier unresolved design questions about formula, reaction names/effects, status definitions, target selection, repeated-element normalization, and line-clear ordering.

### 37.2 First detection-engine implementation

Implemented on `feature/tertistopia-foundation`:
- `godot/scripts/tetris/tetris_board.gd`: each locked cell now records a unique `piece_id`; added `place_piece()` so the session can separate placement from line clearing; retained `lock_piece()` as a backward-compatible place-and-clear helper.
- `godot/scripts/tetris/elemental_reaction_engine.gd`: detects connected two- and three-piece orthogonal groups involving the newly settled piece, prioritizes triples, follows bottommost/leftmost and below/left/right ordering, marks only the selected cells as reacted, and restarts the complete search after each reaction.
- `godot/scripts/tetris/tetris_session.gd`: runs reaction detection after placement and before line clearing; exposes `last_reactions` and a `reactions_resolved` signal.
- `godot/tests/test_reaction_engine.gd`: adds headless checks for pair detection, triple priority, diagonal rejection, gray-cell exclusion, same-piece exclusion, scan order, repeated-element normalization, and sequential reactions from different cells of the new piece.
- `.github/workflows/godot-tests.yml`: runs the reaction-engine test alongside the existing Tetris core test.

The engine currently reports reaction events and marks board cells. It does **not** yet calculate enemy damage, apply enemy statuses, heal the player, create shields, apply enemy affinities, or play reaction animations. Those require the later combat integration layer.

### 37.3 Validation status

- Source files and workflow changes were committed to the development branch through GitHub.
- The GitHub Actions run triggered by these commits must be inspected before claiming the GDScript tests pass.
- The user's prior standalone APK testing applies to the earlier Tetris-only prototype. It does not validate the new reaction engine.
- Keep `main` untouched. Continue only on `feature/tertistopia-foundation`.

### 37.4 Immediate continuation

1. Verify the new GitHub Actions run and correct any parser/test failures.
2. Catalogue lookup is now implemented in `godot/scripts/tetris/elemental_reaction_catalogue.gd` and attached to session reaction events.
3. Tests now cover reaction-before-line-clear ordering, gray-cell persistence after row compaction, and all 70 catalogue definitions.
4. Verify GitHub Actions results, then integrate the reaction event stream with enemy combat only after the detection contract is stable.



## 38. Enemy combat foundation — first implementation — 2026-12-16

### 38.1 Runtime architecture

Implemented on `feature/tertistopia-foundation` as a separate combat layer; the Tetris board and reaction detector remain independent.

- `godot/scripts/combat/enemy_combatant.gd`: enemy identity, type, HP, attack damage, individual settlement counter, disabling duration, shared Slow/Skip suppression token, and one-shot Attack Weaken state.
- `godot/scripts/combat/combat_engine.gd`: player HP, shield, enemy formation, enemy damage/death, leftmost targeting, healing, disabling/suppression application, Attack Weaken, and per-settlement enemy attack processing.
- `godot/tests/test_combat_foundation.gd`: headless acceptance tests for formation ordering, HP/death, leftmost compaction, attack intervals, independent counters, left-to-right simultaneous attacks, suppression, disable pause/expiry, Boss disable immunity, shield consumption, Attack Weaken, healing, and player death.
- `.github/workflows/godot-tests.yml`: now runs the combat foundation test after the Tetris core and reaction-engine tests.

### 38.2 Applied enemy rules

- Attack intervals: Normal 5, Elite 4, Mini-boss 4, Boss 3 settled tetrominoes.
- Every enemy tracks its own counter. Attacks from enemies reaching zero on the same settlement are processed in formation order.
- Formation ordering is Normal, Elite, Mini-boss, Boss; same-rank enemies retain insertion order. Removing a defeated enemy compacts the remaining formation.
- Single-target helper selects the leftmost living enemy.
- A disabling effect pauses that enemy's counter. If its counter is already zero, it attacks immediately on the settlement when the disabling duration expires.
- Reapplying a disabling effect uses the longer remaining duration, not additive stacking. Main Bosses are immune to disabling effects.
- Slow and Skip share one pending counter-suppression token; reapplication refreshes the single token. Main Bosses are immune.
- Attack Weaken reduces the next attack by 25%, rounded down, then expires.
- Healing is a percentage of maximum player HP and is capped at maximum HP.
- Shield refreshes to its supplied percentage of maximum HP and is consumed by one complete enemy attack action. Compound hits are combined before shield absorption; excess damage reaches player HP.
- Player HP reaching zero ends the run. Defeating the final enemy marks encounter victory.

Enemy maximum HP and attack damage are supplied as encounter data; no unapproved universal enemy stat table or affinity chart has been invented.

### 38.3 Remaining integration work

This is the first combat foundation, not the completed battle system. The following remain for subsequent steps:
- Connect each reaction event from `tetris_session.gd` to the approved damage formula and target selection.
- Apply catalogue status effects, including Burn, Slow/Skip, Attack Weaken, healing, and Shield, from reaction definitions.
- Add enemy affinity/resistance/weakness/absorption rules only after the affinity chart is designed.
- Add encounter data, enemy-specific attack patterns/abilities, summons, boss phases, visual feedback, and battle UI.
- Connect combat settlement processing to the actual piece-lock lifecycle in the gameplay scene.

### 38.4 Validation status

- The prior reaction milestone is verified by GitHub Actions run 49757181059: Tetris core tests passed, reaction-engine tests passed, and Android ARM64 debug APK export succeeded.
- The new combat foundation source and tests have been committed to the development branch. GitHub Actions run 49758657515 completed successfully: project import, Tetris core tests, reaction-engine tests, combat foundation tests, and Android ARM64 debug APK export all passed on commit f6ea22ec8c4ac08e22fdd11e2b2f36ca5674ef0f. Subsequent small corrections made Shield expire after the first attack even when its capacity is not fully used, and added a regression test for that case. The latest run for commit aee45c7a1647d2553d95dbab7e7ff88e79ad7b88 is still in progress; verify it before marking the final version validated.
- No Android device test of combat has been performed.
- `main` remains untouched.


## 39. Elemental reaction-to-combat integration — 2026-12-16

### 39.1 Reaction resolution in combat

Implemented on `feature/tertistopia-foundation`:
- `godot/scripts/combat/combat_engine.gd` now accepts the reaction events emitted by `TetrisSession`, reads the attached catalogue definition (or resolves it by key), and calculates damage using the approved formula: `floor(B * A * P * M)`, with pair base 10, triple base 15, attack bonus multiplier, participating-piece multiplier, and catalogue multiplier.
- Single-target reactions damage the leftmost living enemy. AoE reactions deal equal damage to every living enemy.
- Reaction damage is applied before statuses. Status effects are applied only to surviving targets. Catalogue entries with explicitly leftmost-only AoE secondary effects restrict those effects to the leftmost survivor.
- Slow and Skip use the existing shared counter-suppression token and Boss immunity. Attack Weaken uses the existing one-attack reduction. Healing and Shield use the combat foundation's max-HP percentage rules.
- Burn deals 20% of the triggering reaction's final pre-affinity damage at the end of each of the next two player-piece settlements. Reapplication refreshes duration and retains the higher tick damage.
- Reaction resolution returns a structured result containing damage, target IDs, surviving targets, status targets, and support effects, and emits `reaction_resolved`.

### 39.2 Tetris/combat orchestration

- Added `godot/scripts/combat/combat_encounter_session.gd` as a coordinator owning a Tetris session and combat engine.
- It connects `TetrisSession.reactions_resolved` to combat reaction resolution, then connects `piece_locked` to the enemy settlement update. Since the Tetris session emits reaction results before the piece-lock signal, reaction damage and statuses resolve before enemy settlement counters advance.
- The coordinator is a tested integration layer. The existing Tetris-only gameplay screen has not yet been replaced with a full encounter UI or populated with encounter-specific enemy stats; no arbitrary encounter values were added.

### 39.3 Automated tests and validation

- Added `godot/tests/test_reaction_combat.gd` and added it to `.github/workflows/godot-tests.yml`.
- Coverage includes pair/triple formula, attack bonus and floor rounding, single-target selection, AoE damage, retargeting after enemy death, status only on surviving targets, Burn timing and refresh, healing, Shield, AoE status targeting exceptions, and Tetris-session-to-combat signal orchestration.
- GitHub Actions run [49760666378](https://github.com/dattastorejp-pixel/Tertistopia/actions/runs/49760666378) completed successfully on source commit `edd1dd05e975fec57ea8db49ae70ff9b60c22536`: project import, Tetris core tests, elemental reaction engine tests, combat foundation tests, reaction-to-combat integration tests, Android ARM64 debug APK export, and APK artifact upload all passed.
- This is CI validation only; no reaction/combat Android device test has been performed.
- Keep `main` untouched.


## 40. First playable battle screen — 2026-12-16

### 40.1 Battle layout and runtime wiring

Implemented on `feature/tertistopia-foundation`:
- Replaced the Tetris-only prototype presentation in `godot/scripts/tetris/gameplay_screen.gd` and `godot/scenes/tetris_game.tscn` with the first battle-screen composition: player panel and avatar placeholder on the left, semi-transparent 10×24 Tetris board in the middle, and enemy formation cards on the right.
- Preserved touch controls (left, right, rotate, soft drop, hard drop) and Back navigation; controls are disabled and gravity stops when the encounter ends or the board blocks.
- Added player HP and Shield display, enemy HP bars, per-enemy attack counters, status labels, three-piece preview row, last line-clear count, reaction damage feedback, enemy attack feedback, and victory/defeat/board-blocked states.
- The screen now owns a `CombatEncounterSession`, uses its Tetris session, and connects real combat signals for HP, enemy updates/defeat, enemy attacks, and run completion.
- A single `Training Construct` (Normal, 100 HP, 8 attack) is used as an explicitly temporary screen-integration fixture. These are not approved production encounter values or a universal enemy-stat table. Production encounter data remains a separate task.
- The avatar and enemy artwork are procedural placeholders; final character art, enemy art, animations, enemy affinities, boss intent/telegraphs, and production encounter data remain unfinished.
- Line-clear damage is not implemented because its base-damage value remains undecided; the screen currently reports the number of lines cleared.

### 40.2 Automated validation

- Added `godot/tests/test_battle_screen.gd` and a corresponding CI step.
- The smoke test loads the battle scene, checks the encounter/combat wiring and training fixture, settles a Tetris piece and verifies the enemy counter advances, then defeats the final enemy and verifies victory stops gravity.
- GitHub Actions run [49761467084](https://github.com/dattastorejp-pixel/Tertistopia/actions/runs/49761467084) completed successfully on commit `aa12faf80bcddb33d9d6494359b904e6417003fe`: project import, Tetris core, elemental reaction engine, combat foundation, reaction-to-combat integration, battle-screen integration tests, Android ARM64 debug APK export, and artifact upload all passed.
- Android debug APK artifact: `Tertistopia-Android-debug` (available from the Actions run; artifact retention is 14 days).
- This is automated CI validation only. The new battle screen has not yet been installed or tested on the user's Android device. Keep `main` untouched.

 
## 41. Multi-wave encounter campaign foundation — 2026-12-17

### 41.1 Data-driven encounter definitions
- Added `godot/scripts/combat/encounter_catalogue.gd` with a named `prototype_gauntlet` campaign and three encounter definitions:
  1. Training Yard: two Normal enemies.
  2. Elite Outpost: one Normal enemy and one Elite.
  3. Boss Gate: one Mini-boss and one Boss.
- All names and HP/attack values in this catalogue are explicitly development fixtures for validating loading, ordering, and progression. They are not final balance, canonical enemy stats, or affinity rules.
- Unknown campaign IDs return an empty definition list; no silent fallback campaign is selected.

### 41.2 Campaign progression and battle UI
- `CombatEncounterSession` accepts an optional campaign ID. An empty ID preserves the original standalone combat-coordinator behavior for existing tests and other callers.
- When a campaign is selected, the coordinator loads the first formation and watches enemy-defeat events. Defeating the last enemy in an intermediate formation loads the next definition into the same combat engine.
- Player HP, Shield, Tetris board, and piece queue persist between formations. The campaign ends only after the final formation is defeated or the player is defeated.
- `CombatEngine.auto_finish_when_all_enemies_defeated` defaults to true for backward compatibility; the campaign coordinator disables it during intermediate formations and re-enables it for the final encounter.
- Battle screen displays the current wave number and encounter title; existing enemy cards show Normal, Elite, Mini-boss, and Boss types.

### 41.3 Automated validation
- Added `godot/tests/test_encounter_campaign.gd`; extended `godot/tests/test_battle_screen.gd` to verify progression through Normal, Elite, Mini-boss, and Boss formations.
- Tests cover three definitions, unknown campaign handling, automatic next-wave loading, persistent player HP/Shield, six defeated prototype enemies, and final victory.
- The first CI attempt exposed a backward-compatibility issue: the coordinator's default constructor loaded the prototype campaign, interfering with existing standalone reaction-combat tests. Fixed by making campaign selection opt-in; the battle screen explicitly selects `prototype_gauntlet`.
- The first two CI attempts exposed and fixed backward-compatibility and typed-empty-array issues. Final validation of commit `894219bd3c2d9efd070fe37dc9713feeb43fb66e` passed in GitHub Actions run [49928941877](https://github.com/dattastorejp-pixel/Tertistopia/actions/runs/49928941877): project import, Tetris core, elemental reaction engine, combat foundation, reaction-to-combat integration, battle-screen progression through all three encounters, encounter campaign tests, Android ARM64 debug APK export, and artifact upload all passed.
- Android debug APK artifact: `Tertistopia-Android-debug` (run 49928941877; artifact retention 14 days). The user tested the multi-wave Android build and confirmed all four checks passed: Training Yard advances to Elite Outpost; Elite Outpost advances to Boss Gate; player HP and Shield persist between encounters; defeating the final boss shows Victory. These are user-confirmed Android results, in addition to the earlier 5/5 single-enemy battle-screen checks.
- Keep `main` untouched.

## 42. Meta Upgrade tree — full design (approved 2026-12-16)

This section records the complete Meta Upgrade tree design supplied and approved by the user. It is the authoritative reference for node names, themes, structure, prerequisite order, effects, specialization forks, and shared rules. It finalizes the structure approved in Section 25 and the path-length decision in Section 27.4. All numerical effect values below are initial design values subject to balance tuning; node names, themes, and structure are approved.

### 42.1 Central Hub — one-time major upgrades

The Central Hub is unlocked by a one-time paid unlock; its cost remains TBD. Every Central Hub upgrade is a one-time purchase with a major effect. There are no repeatable Central Hub levels. All Central Hub upgrades can eventually be purchased; none are mutually exclusive.

| Node | Effect (major, one-time) |
|---|---|
| Soul Vessel | +50 Max HP (all runs) |
| Sturdy Frame | +10% incoming damage reduction |
| Artisan's Touch | +20% permanent-currency gain from all sources |
| Runner's Breath | -10% base falling speed |
| Second Wind | Revive once per run at 50% HP |
| Wealth Seeds | +10% starting run gold |
| Packing Prowess | +3 Relic backpack slots |
| Gear Vault | +3 Tetris Equipment backpack slots |

### 42.2 Grand Keystones — four branch gateways

Each Grand Keystone is a one-time major upgrade and the gateway to its corresponding independent branch.

| Grand Keystone | Gateway to | Effect (major, one-time) |
|---|---|---|
| Tidal Core | Tides | +25 Max HP, +15% damage reduction |
| Storm Heart | Tempest | -15% base falling speed, +10% line-clear damage |
| Ember Soul | Ember | +30% reaction damage, +20% line-clear damage |
| Verdant Bloom | Verdant | +20% permanent-currency gain, +15% run gold, heal 15 HP per node cleared |

### 42.3 Grand Keystone prerequisite path lengths

The number of prerequisite nodes before each Grand Keystone differs by branch:

| Branch | Prerequisite nodes before Grand Keystone |
|---|---:|
| Tides | 2 |
| Tempest | 2 |
| Ember | 3 |
| Verdant | 4 |

These counts resolve the earlier equal-versus-different path-length question. They describe the prerequisite path leading to each Grand Keystone, not the approximate post-keystone branch sizes recorded in Section 34.6.

### 42.4 Tides — defense and survival

Nodes are listed in prerequisite order.

| Node | Type | Effect |
|---|---|---|
| Tidal Resilience | Single | +20 Max HP |
| Tidal Ward | Single | +5% damage reduction |
| Fortify | Repeatable, diminishing returns | +3% damage reduction per level (diminishing returns) |

Exclusive specialization is refundable. Choose one; purchasing it locks the competing path and its dependents:

- **Basalt Bulwark** — +15% damage reduction. Locks the HP/healing path (Living Spring and dependents).
- **Living Spring** — heal 10 HP at the start of each battle. Locks the damage-reduction path (Basalt Bulwark and dependents).

### 42.5 Tempest — speed and action loop

Nodes are listed in prerequisite order.

| Node | Type | Effect |
|---|---|---|
| Swift Flow | Single | -5% falling speed |
| Quick Hands | Single | Line clears resolve 8% faster |
| Gale | Repeatable, diminishing returns | -3% falling speed per level (diminishing returns) |

Exclusive specialization is refundable. Choose one; purchasing it locks the competing path and its dependents:

- **Storm Surge** — line clears grant +5% damage for 10 seconds (stacking). Locks the control path (Chrono Coil and dependents).
- **Chrono Coil** — -20% falling speed while no enemy has an active attack counter. Locks the surge path (Storm Surge and dependents).

### 42.6 Ember — offense and reactions

Nodes are listed in prerequisite order.

| Node | Type | Effect |
|---|---|---|
| Ember Grasp | Single | +10% reaction damage |
| Firelight | Single | +10% reaction damage, +5% critical-hit chance |
| Conflagration | Single | +10% line-clear damage |
| Inferno | Repeatable, diminishing returns | +6% reaction damage per level (diminishing returns) |

Exclusive specialization is refundable. Choose one; purchasing it locks the competing path and its dependents:

- **Inferno Focus** — +25% reaction damage. Locks the critical path (Spark Discipline and dependents).
- **Spark Discipline** — +15% critical-hit chance. Locks the raw-damage path (Inferno Focus and dependents).

### 42.7 Verdant — economy and meta-growth

Nodes are listed in prerequisite order.

| Node | Type | Effect |
|---|---|---|
| Green Thumb | Single | +5% permanent-currency gain |
| Growth Spiral | Single | +5% permanent-currency gain |
| Bountiful | Single | +5% run gold |
| Lifewell | Single | Heal 8 HP per node cleared |
| Harvest | Repeatable, diminishing returns | +4% run gold per level (diminishing returns) |

Exclusive specialization is refundable. Choose one; purchasing it locks the competing path and its dependents:

- **Golden Harvest** — +15% permanent-currency gain. Locks the sustain path (Eternal Roots and dependents).
- **Eternal Roots** — heal 20 HP per node cleared. Locks the economy path (Golden Harvest and dependents).

### 42.8 Shared rules

- Ordinary and repeatable branch upgrades are non-refundable.
- A branch-defining exclusive upgrade is refundable for 100% of its purchase cost.
- Refunding a branch-defining exclusive upgrade automatically refunds all dependent upgrades in the locked path/branch for 100% of their purchase costs and restores access to the competing path. Independent upgrades are unaffected.
- Do not show a specialization-consequence preview before committing. The restriction is discovered after purchase.
- Repeatable nodes have increasing costs and diminishing returns. There is no universal maximum level unless a specific node defines one.
- The four branch themes are: Tides = water/earth survival; Tempest = wind/electric speed; Ember = fire/chaos offense; Verdant = heal/economy.
- Branch backgrounds are static. Each branch has its own theme, palette, emblem, node art, and static background.
- The Central Hub uses a generic core symbol and has no dedicated emblem.

### 42.9 Costs, balance, and implementation status

- The Central Hub one-time unlock price and individual node purchase costs remain TBD; this design does not authorize inventing costs.
- All numerical effect values in this section are initial design values subject to balance tuning. Preserve the approved node names, themes, structure, prerequisite order, and specialization relationships unless the user approves a revision.
- This section records approved design only. It does not mean the Meta Upgrade tree, purchase logic, currency integration, save persistence, refund logic, or tree UI has been implemented or tested.
- This complete section supersedes older Handoff statements that exact Meta Upgrade node names, branch themes, effects, or Grand Keystone prerequisite lengths remain to be designed or approved, including the stale continuation notes in Sections 27.3, 33.5, and the unresolved-content wording in Section 34.6. Retain those older sections as historical records; use this Section 42 as the current authority for the full tree design.



### 43. Meta Upgrade implementation architecture

The implementation architecture is documented in `godot/docs/meta_upgrade_implementation_architecture.md` (commit `707713c29e535b30117fb56e7b8902f55f4890c6`).

Architecture baseline:
- One shared, data-driven Meta Upgrade system for Central Hub, Tides, Tempest, Ember and Verdant.
- 298 approved design rows: Hub 51, Tides 57, Tempest 57, Ember 64, Verdant 69.
- Separate responsibilities for node definitions/catalogue validation, player profile/persistence, transaction service, typed effect resolver, run/battle runtime and presentation-only UI.
- Stable node IDs; save owned levels and specialization choices, not display names or derived effects.
- Permanent currency only for Meta Upgrade purchases; run gold remains run-scoped.
- Purchases/refunds must be transactional and persist successfully before ownership/balance changes become visible.
- Costs remain TBD; no purchase path is enabled until owner-approved prices and cost curves exist.
- Typed declarative effect definitions only; never execute effect-description prose as code.
- Preserve distinct Shield operations, shared HP snapshots, timed-effect scopes, counter lifetimes and settlement event IDs.
- A settlement barrier must defer campaign wave advancement until reactions, line clears and all settlement effects finish. Current source can load the next wave immediately on reaction defeat before the same piece's line clear; fix this before integrating event-driven Meta Upgrade effects.
- Implementation sequence: catalogue reconciliation → profile/persistence → purchase/refund service → static effect snapshot → event-driven effects → UI and Android validation.
- Architecture document is a technical baseline, not gameplay implementation. No purchase, save, currency or effect system was added by this documentation work.
- `main` remains untouched; development branch only.
