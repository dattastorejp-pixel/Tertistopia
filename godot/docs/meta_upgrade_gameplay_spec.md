# Meta Upgrade Gameplay Specification

**Status:** System-level gameplay specification; design reference, not implementation authorization.  
**Target:** Godot 4.3, Android landscape.  
**Branch:** `feature/tertistopia-foundation`  
**Companion catalogue:** [meta_upgrade_node.md](meta_upgrade_node.md)

## 1. Purpose and authority

This document defines the shared gameplay rules and implementation contracts for Tertistopia's Meta Upgrade system.

- `meta_upgrade_node.md` is the authoritative node catalogue: IDs, names, types, effects, prerequisites, refund flags, specialization paths, rationale/dependencies and design status.
- This file defines how the system should interpret and execute those definitions.
- The catalogue and this specification must be read together. Neither authorizes changing an approved node's identity, effect, prerequisite or topology.
- If a node effect is marked provisional or its implementation dependency is unresolved, do not invent a final mechanic. Keep it explicitly blocked/configurable until approved.
- This specification records design intent. It does not claim that the purchase system, effect application, save persistence, refund logic or UI is implemented or tested.

## 2. Scope and planned capacity

The current full-tree planning targets are:

| Section | Target nodes |
|---|---:|
| Central Aether Core Hub | 51 |
| Tides | 57 |
| Tempest | 57 |
| Ember | 64 |
| Verdant | 69 |
| **Total planned capacity** | **298** |

The unified catalogue contains Central Hub (51), Tides (57), Tempest (57), Ember (64) and Verdant (69), for 298 documented nodes across all five branches.

All branches must use the exact shared 10-column schema defined in `meta_upgrade_node.md`. New branches and nodes must not introduce a second incompatible data format.

## 3. Currency and economy separation

### 3.1 Permanent currency

- Meta Upgrade purchases use **permanent currency only**.
- Permanent currency is distinct from run gold.
- Permanent currency is the currency used to unlock permanent Meta Upgrade progression.
- Permanent-currency gain bonuses in the catalogue affect permanent-currency sources, not run gold, unless a node explicitly says otherwise.

### 3.2 Run gold

- Run gold belongs to the current run's economy.
- Run gold must never be accepted as payment for Meta Upgrade purchases.
- Run-gold bonuses affect run-gold sources/starting run gold as stated by their node effects; they do not silently modify permanent currency.

### 3.3 Costs and insufficient funds

- Central Hub unlock costs and individual node purchase costs are currently **TBD**.
- Do not invent costs, scaling, discounts, refunds in currency amounts, or a conversion rate between currencies.
- A purchase must be rejected if the player's permanent-currency balance is below the approved cost.
- A rejected purchase must not change ownership, specialization locks, save data or currency.
- Currency deduction and ownership update must be atomic: never deduct currency if the purchase cannot be committed.

## 4. Node types and purchase behavior

Interpret node types as follows:

| Type | Intended behavior |
|---|---|
| `Single` | One-time purchase. Cannot be purchased again after owned. |
| `Repeatable` | Can be purchased multiple times, subject to its defined level/cost/effect rules. |
| `Grand Keystone` | One-time major branch unlock, subject to all listed prerequisites. |
| `Exclusive Fork` | One-time specialization choice; activates one path and locks its competing path. Refund behavior is explicitly defined below. |

General rules:

- A node is purchasable only when all prerequisites are owned, the node is not already owned (unless Repeatable), its path is not locked, the player can afford it with permanent currency, and any other explicit purchase conditions are met.
- Prerequisite lists are AND requirements: every listed prerequisite must be satisfied.
- A node must not become purchasable merely because it is visible in the tree.
- Ownership and purchase eligibility are separate states.
- Unknown node types, missing prerequisite IDs, duplicate IDs and invalid graph references must fail validation rather than silently receive fallback behavior.
- Repeatable nodes require an explicit level count in saved state. The documented Hub/Tides design currently has eight Repeatable nodes: Fortify and the seven Tetromino Affinity upgrades. Fortify's diminishing-return formula and all Repeatable purchase-cost progressions remain unspecified; do not invent them.
- No universal repeatable-node maximum is assumed. A maximum exists only if an approved node definition specifies one.

### 4.1 Standalone Central Hub Tetromino Affinity cluster

The Central Hub contains seven independent Repeatable upgrades:

| Node | Tetromino | Element | Per-level bonus | Maximum |
|---|---|---|---:|---:|
| Water Affinity | I | Water | +0.5% relative selection weight | Level 50 / +25% |
| Earth Affinity | O | Earth | +0.5% relative selection weight | Level 50 / +25% |
| Chaos Affinity | T | Chaos | +0.5% relative selection weight | Level 50 / +25% |
| Wind Affinity | S | Wind | +0.5% relative selection weight | Level 50 / +25% |
| Fire Affinity | Z | Fire | +0.5% relative selection weight | Level 50 / +25% |
| Electric Affinity | J | Electric | +0.5% relative selection weight | Level 50 / +25% |
| Heal Affinity | L | Heal | +0.5% relative selection weight | Level 50 / +25% |

Rules:

- Each affinity is an independent upgrade. Players may level all seven independently; there is no one-choice specialization.
- These seven nodes form an isolated cluster within the Central Hub. They have no prerequisites and are not connected to any other Central Hub node.
- Each level adds 0.5% to the selected tetromino's **relative selection weight**, not 0.5 percentage points to its final probability.
- At level 50, that tetromino's base selection weight is multiplied by 1.25. The random generator then normalizes the complete set of seven weights when selecting a piece.
- All seven tetrominoes must remain eligible to appear. Affinity changes probability only; it must not force, guarantee, remove or suppress a piece.
- Preserve the existing true-random selection model; do not introduce a 7-bag generator as part of this upgrade.
- The exact normalization implementation, numerical precision/rounding, and interaction with any future random modifiers must be specified and tested before gameplay integration.
- Each affinity has a hard maximum of level 50. The catalogue defines no cost progression; do not invent one. Purchases use permanent currency under the shared currency rules.

## 5. Prerequisite graph and specialization paths

- The node catalogue is the source of truth for prerequisite IDs.
- The graph must be acyclic (DAG). Circular prerequisite chains are invalid.
- Every prerequisite reference must resolve to a node in the same branch, except explicitly documented external links such as Tides' two TBD Central Hub entry prerequisites.
- External prerequisite links must remain configurable until their final Hub connections are approved.
- Branch display order/column position is presentation data; it must not replace prerequisite validation.
- Optional nodes must remain optional. Do not add implicit prerequisites simply to make the graph look linear.

### 5.1 Tides specialization

- Both `basalt_bulwark` and `living_spring` require S3 (`Forking Current`).
- Purchasing Basalt Bulwark locks Living Spring and LS-01–LS-20.
- Purchasing Living Spring locks Basalt Bulwark and BB-01–BB-20.
- The two specialization choices are mutually exclusive.
- Shared trunk nodes Fortify and S4–S11 are optional relative to reaching S3 and selecting a specialization.
- Internal Tier 3 sub-lanes within each specialization are non-exclusive. Both lanes are required to reach that specialization's final capstone, according to the catalogue prerequisites.
- BB-16 and LS-12 enhance S6 (Steady Rhythm) but do not make S6 a hard prerequisite. If S6 is not owned, those enhancement effects remain inactive. The UI must communicate this dependency clearly.

## 6. Refund and specialization-lock rules

- Ordinary Single nodes and Repeatable branch upgrades are non-refundable.
- A branch-defining Exclusive Fork purchase is refundable for **100% of that fork node's purchase cost**.
- Refunding the selected fork automatically refunds every dependent node in the locked specialization path for 100% of each dependent node's actual purchase cost, restores the competing path, and leaves independent nodes unaffected.
- Refund processing must be atomic: either the entire valid refund operation succeeds or no ownership, lock or currency state changes.
- Do not refund unrelated shared-trunk or other independent purchases.
- The catalogue's `refundable` field identifies the fork choice itself. Dependent-path refund behavior is governed by this section and graph dependency/branch membership, not by marking every dependent node refundable.
- No specialization-consequence preview is required before committing to a fork; the approved design says the restriction is discovered after purchase. The UI must still clearly show the current lock after the purchase.
- Do not add extra refund fees, penalties, partial refunds or lock persistence after the fork is refunded.

## 7. Persistence and run lifecycle

The Meta Upgrade system is permanent progression, not a per-run upgrade shop.

- Purchased node ownership and Repeatable node levels must persist across application restarts and future runs.
- Permanent-currency balance must persist.
- The selected Tides specialization and its lock state must persist consistently with the owned fork node.
- A new run must not reset Meta Upgrade ownership, levels, permanent currency or specialization choice.
- A run reset may reset run-scoped values such as run gold, current HP, temporary Shield, active buffs and current encounter state; it must not reset permanent Meta Upgrade progression.
- Save loading must validate node IDs against the current catalogue. Unknown/removed IDs must not be silently mapped to another node.
- Save writes must be safe against partial purchase/refund updates. Prefer one versioned Meta Upgrade save section or equivalent atomic save transaction.
- Save schema versioning/migration strategy remains an implementation task; preserve unknown data safely where feasible and never discard player progression without an explicit migration decision.

## 8. Effect application and gameplay integration

### 8.1 General contract

- Node ownership is the source of truth for whether a Meta Upgrade effect is active.
- Effects should be applied through a centralized, testable Meta Upgrade effect/stat provider rather than scattering node-ID checks throughout unrelated UI scripts.
- Combat, Tetris, encounter, inventory and economy systems should request the relevant derived stats/modifiers or receive well-defined event callbacks.
- Do not permanently mutate base enemy/player definitions to represent a Meta Upgrade bonus. Keep base values and owned-upgrade modifiers separable to prevent double application across waves, battles or reloads.
- Recompute derived modifiers deterministically from owned nodes/levels, or use an equivalently safe mechanism that guarantees each effect is applied exactly once.
- Effects must respect their stated scope: all runs, battle, wave, enemy attack action, reaction event, player piece settlement, line clear, revive, inventory capacity or economy source.
- Trigger-based effects must execute once at their specified event boundary. Secondary effects must not recursively retrigger the same originating event unless the node explicitly says so.
- Clamp HP healing to missing HP unless a node explicitly defines another behavior.
- Shield expiration and stacking must follow the node effect and the approved combat rules; do not infer that Shield persists across attacks or waves.

### 8.2 Unresolved or gated systems

The following require separate technical specifications/approval before their nodes are implemented:

- Percentage damage-reduction stacking and ordering. All nodes marked provisional for percentage DR remain blocked until the global formula is approved.
- Critical-hit implementation remains provisional: the Ember catalogue records the approved design formula (1.5 baseline, additive critical-damage bonuses, one roll per event and floor rounding), but implementation-level event integration and tests must be finalized before activation.
- Combo state, combo timer and combo-step calculation.
- Score calculation and line-clear score modifiers.
- High-stack threshold definition and evaluation timing.
- Temporary Shield from Overhealth and its interaction with existing Shield.
- Full Shield-operation support and integration: flat grants, Max-HP-based percentage grants, reaction-base percentage bonuses, current-Shield amplification, and their interaction with replacement, same-event aggregation and expiration rules.
- Timed buffs and their clocks, pause behavior, stacking/refresh rules and expiration.
- Perfect Clear detection and its damage event.
- Repeatable Fortify diminishing-return and cost formulas.
- Any other catalogue entry whose `design_rationale` says its implementation dependency is unresolved.

A provisional effect may be displayed as planned, but must not be treated as active gameplay or silently assigned a guessed formula.

## 9. Tides-specific mechanics contracts

These rules are locked design clarifications recorded in the Tides catalogue and must be preserved during implementation.

### 9.1 Shared Shield grant and modification types

Shield operations must preserve the distinction between the following effect types. A value such as `+8 Shield` is a flat amount, not a percentage of Max HP.

1. **Flat Shield grant:** Add a fixed Shield amount, such as `+8 Shield`.
2. **Max-HP-based percentage Shield grant:** Grant Shield calculated from a percentage of the player's Max HP, such as `+10% Max HP` as Shield.
3. **Reaction-base percentage bonus:** Increase a defined base reaction-Shield amount by a percentage. This is the calculation used by Tides nodes such as S2 and BB-01; it is not a percentage of Max HP or a multiplier on already-held Shield.
4. **Current-Shield amplification:** Increase Shield already held by the player. For an amplification percentage (p), calculate:
   [
   S_{new} = S_{current} + \left\lfloor S_{current} \times \frac{p}{100} \right\rfloor
   ]
   For example, amplifying 40 current Shield by 25% produces 50 Shield. If no Shield is currently held, this operation has no effect; it does not create Shield from zero.

These operations must have distinct identifiers/handlers in the future combat effect system. Never silently reinterpret a flat amount as a percentage, or treat a reaction-base bonus as current-Shield amplification.

The existing Tides rules remain authoritative for their specified cases: reaction percentage bonuses are combined against the base reaction-Shield amount, then floored, and flat bonuses are applied afterward. Existing Shield replacement and single-attack expiration rules remain unchanged unless a separately approved effect explicitly changes them. An amplification modifies the current Shield amount and retains that Shield's existing expiration boundary.

### 9.2 Reaction Shield bonus calculation

- Add all applicable percentage reaction-Shield bonuses together.
- Multiply the base reaction Shield by (1 +) the summed percentage bonus.
- Floor the result.
- Apply flat Shield bonuses after percentage calculation and flooring.
- Standard single-attack Shield expiration applies: Shield expires immediately after the next single enemy attack action and does not persist across attacks or waves.
- Separate reaction events retain the normal Shield replacement behavior unless a specific node explicitly changes same-event stacking.
- When LS-13 and LS-20 both grant Shield from one reaction event, combine their amounts into one `apply_shield()` call.

### 9.3 Reaction healing bonus calculation

- Add all applicable percentage reaction-healing bonuses together.
- Multiply base reaction healing by (1 +) the summed percentage bonus.
- Floor the result.
- Add applicable flat reaction-healing bonuses afterward.
- Clamp final HP restoration to missing HP.
- Capture one `pre_reaction_hp` snapshot immediately before the reaction event's healing effects.
- Evaluate S10, LS-15 and LS-20 HP thresholds against that same snapshot.
- Process all effects for that reaction event exactly once. Secondary healing and Shield grants do not recursively trigger the same event or duplicate node effects.

### 9.4 Wave-start healing snapshot

- Capture one `pre_wave_hp` snapshot immediately before any wave-start healing occurs.
- Evaluate all wave-start HP-threshold conditions against this same snapshot, so earlier heals cannot change eligibility for later effects.
- Determine all eligible threshold-based heals before applying the wave-start heal group.
- Apply eligible heals and clamp aggregate healing to `Max HP - pre_wave_hp`.
- Wave-start recovery nodes do not trigger at Wave 1/battle start unless their own effect explicitly says battle start.

### 9.5 S6 battle-wide settlement counter

- Count player Tetris piece settlements across the entire battle, including consecutive waves.
- Trigger S6 on every sixth settlement.
- Reset the counter only when the entire battle ends, not when an intermediate wave ends.
- S6 grants +6 Shield with standard next-single-enemy-attack expiration.
- BB-16 increases that S6 grant to a total of 10 Shield when owned.
- LS-12 additionally heals 5 HP when that S6 grant triggers, when owned.
- BB-16 and LS-12 effects are dormant unless S6 is also owned; S6 is not a hard prerequisite for purchasing either enhancement.

### 9.6 Attack-resolution effects

- Flat damage reduction must be applied at the explicitly stated point in the enemy attack-resolution sequence.
- BB-04 applies only when Shield is active, before Shield absorbs the attack.
- BB-12 applies only when Shield is absent, immediately before HP damage.
- BB-17 applies unconditionally to each enemy attack action.
- BB-20 applies an additional 4 flat reduction while Shield is active and stacks additively with BB-04 and BB-17.
- Flat reduction cannot reduce attack damage below zero.
- LS-08 heals +3 only after an enemy attack action that caused positive HP loss and only if the player remains above 0 HP after damage. It cannot prevent defeat.
- BB-18 evaluates remaining Shield after combined attack damage/flat reduction absorption and before Shield expires; healing is floor(remaining Shield / 2), capped at missing HP.

### 9.7 Tides provisional percentage DR

The following remain provisional until a global percentage damage-reduction implementation and stacking formula is approved: Tidal Ward, Tidal Core's DR component, Fortify, S5, S9, S11, Basalt Bulwark, BB-03, BB-05, BB-10, BB-13, BB-19 and LS-10.

Do not activate these effects using an invented additive/multiplicative formula. Flat damage-reduction nodes are separate from this unresolved percentage-DR formula.

### 9.8 Tides balance warning

With Basalt Bulwark's BB-04, BB-17 and BB-20 all active while Shield is present, flat damage reduction can total 11 per enemy attack action. This is explicitly flagged for balance testing, especially against low-damage attacks and its interaction with BB-18 Aegis Overflow. Do not change the approved values without owner approval.

## 17. Verdant-specific mechanics contracts

These owner-approved rules define intended Verdant behavior only; no corresponding gameplay implementation is claimed.

### 17.1 Currency scopes and percentage stacking

- Permanent currency and run gold are separate. Meta Upgrade purchases use permanent currency only; run gold cannot purchase Meta Upgrades.
- Percentage modifiers add within their eligible source scope. Permanent-currency modifiers never affect run gold, and run-gold modifiers never affect permanent currency.
- Harvest level L contributes `4% * (0.90^(L - 1))` percentage points to run-gold gain. Sum owned-level contributions; costs remain TBD.
- GH-10 activates +8% permanent-currency gain for eligible awards in the immediately following battle after a victory, not the battle just won. It expires at that next battle's end or on run reset.
- GH-15 grants +12 run gold at Wave 2+ start and activates +8% permanent-currency gain for awards in that wave only; expires unused at wave end.
- GH-20 global +25% permanent-currency gain applies to standard eligible permanent-currency sources. A battle-victory permanent-currency base reward receives +25% global and +15% victory bonuses additively (+40%) once, followed by eligible flat permanent-currency grants. Its +25% run-gold modifier and +20 victory grant are run-gold only.
- GH-21 grants +8 run gold per node clear. Every fourth node cleared in a run adds +6 percentage points to permanent-currency gain for the remainder of that run; milestones accumulate and counter/bonus reset on new run.
- GH-12 increments a battle counter at most once per qualifying settlement (reaction plus at least one line clear). On victory only, grant +6 flat permanent currency per increment once at victory payout after applicable percentage multipliers. Defeat pays nothing. Reset at every battle end, including defeat. Flat payout is non-recursive.
- Base reward tables and purchase costs remain TBD.

### 17.2 Healing and HP snapshots

- Reaction healing sums applicable percentage bonuses, multiplies base healing, floors, adds flat bonuses and clamps to missing HP.
- Capture one `pre_reaction_hp` snapshot before reaction healing effects; evaluate all thresholds against it. Secondary healing does not recursively trigger the same event.
- Wave-start healing uses one `pre_wave_hp` snapshot captured before any wave-start healing. Evaluate all thresholds against that snapshot, then apply eligible heals and clamp aggregate healing to missing HP.
- Wave 2+ effects occur only after the previous player settlement fully resolves. Do not trigger wave recovery at Wave 1/battle start unless explicitly specified.
- Node-clear healing evaluates its threshold at the node-clear event, clamps to missing HP and does not recursively trigger other effects.

### 17.3 Shield operations and wave transitions

- Use distinct Shield operations from Section 9.1: flat grant, Max-HP percentage grant, reaction-base percentage bonus, current-Shield amplification and additive modification of currently held Shield.
- ER-12 uses `S_new = S_current + floor(S_current * 15 / 100)`; no effect at zero Shield; preserves existing expiration.
- ER-16, when a reaction heals while Shield is active, uses `S_new = S_current + 5`. It triggers once per reaction event, does not replace Shield, is non-recursive and preserves existing expiration.
- **Wave transition order:** finish the previous settlement; expire Shield carried from the previous wave; capture `pre_wave_hp`; evaluate/apply eligible wave-start healing; aggregate simultaneous ER-10 (+6), ER-15 (+6), ER-18 (+8) and ER-20 (+10) flat Shield grants into one grant; apply once before/at next-wave enemy initialization. Previous-wave Shield is not carried forward. New Shield expires after the next single enemy attack or battle end.
- Aggregation prevents simultaneous grants overwriting one another; it does not preserve expired previous-wave Shield.

### 17.4 Shared counters, settlement and timed effects

- VD-07 and GH-16 use the battle-wide player piece-settlement counter shared with Tides S6 and Tempest TM-04/CC-10. Count across waves; reset only at battle end.
- GH-05 and GH-21 use run-scoped node-clear milestones; GH-11 uses a run-scoped battle-win counter. Reset those at new run. GH-12 resets at every battle end.
- Complete every effect caused by a player settlement before campaign progression or next-wave enemy initialization. Preserve placement → reaction → line clear.
- VD-12 lasts 8 gameplay-time seconds, pauses during pause/suspension, refreshes its own timer and clears at battle end.
- Verdant bonus damage resolves after its origin event and required formation compaction; no recursive reactions, statuses or bonus-damage triggers.
- VD-05 is combat-only: on a battle node clear, if Shield is zero, grant +4 flat Shield; expires after the next single enemy attack or battle end.

### 17.5 Required implementation tests and unresolved dependencies

- Test currency scopes, additive modifiers, GH-10 next-battle window, GH-15 wave window, GH-20 +40% victory calculation, GH-12 victory-only payout/defeat reset and GH-21 accumulating milestones/reset.
- Test shared HP snapshots, non-recursive healing, node-clear effects, combat-only VD-05, ER-16 additive Shield and ER-12 current-Shield amplification.
- Test previous-wave Shield expiration before new wave grants, one combined wave-start Shield grant, single-attack expiration and battle-end cleanup.
- Test shared battle-wide settlement counter across waves and settlement completion before campaign progression.
- Costs, reward tables, Harvest cost progression, timed buffs, line-clear damage, reward settlement, node-clear hooks, counters, Shield modification and wave-start aggregation remain implementation dependencies. Do not claim them implemented before code and tests exist.

## 10. UI/UX requirements

- The Meta Upgrade screen must expose Central Hub and each branch as navigable sections.
- The tree must communicate node identity, effect, type, prerequisites, ownership/purchase state, cost (when defined), and whether a node is currently available.
- Locked nodes must show why they are locked (missing prerequisites, competing specialization lock, insufficient permanent currency, or unresolved/disabled implementation status).
- Clearly distinguish owned, available, locked, provisional/disabled and refundable fork states. Do not use color alone; pair color with labels/icons/text.
- Show the permanent-currency balance. Never present run gold as Meta Upgrade purchasing currency.
- Fork selection must clearly show the selected path and locked competing path after purchase.
- BB-16 and LS-12 must explain that their bonus requires S6 ownership without making S6 a purchase prerequisite.
- Costs remain TBD; do not show invented prices or enable purchases until approved cost data exists.
- Touch targets and scrolling/zoom/navigation must work on Android landscape. The full 298-node planned tree must not be forced into one tiny static screen; use branch navigation and readable scrolling/zooming/compact views as needed.
- Tree presentation must not alter the prerequisite graph or unlock rules.

## 11. Data validation and automated tests

Before loading the catalogue into the game, validate:

1. All node IDs are unique across the full catalogue.
2. Every node uses the canonical 10-column schema.
3. Branch and node types are recognized.
4. Every prerequisite ID resolves, except explicitly marked configurable external TBD links.
5. The prerequisite graph is acyclic.
6. Exclusive fork definitions are paired and their locked paths are valid.
7. Repeatable nodes have defined repeatable behavior before purchases are enabled.
8. Provisional nodes cannot be activated as if finalized.
9. All node effects have a known implementation handler or remain explicitly disabled.
10. No node uses run gold for Meta Upgrade purchases.

Automated gameplay tests should cover at least:

- Purchase success, insufficient currency, duplicate Single purchase, missing prerequisite and atomic failure.
- Permanent-currency deduction and strict separation from run gold.
- Persistence across save/load, application restart and new run.
- Repeatable purchase level tracking and cost/effect calculation once approved.
- Exclusive fork purchase, opposite-path lock, full dependent refund, competing-path restoration and independent-node preservation.
- Graph validation and invalid/missing IDs.
- Each event-triggered effect firing exactly once at the correct scope.
- Tides reaction healing/Shield math, snapshot thresholds, non-recursion, Shield expiration, S6 counter across waves and attack-resolution ordering.
- Regression tests confirming that unowned nodes have no effect and owned effects are not applied twice.

## 12. Implementation sequence

Recommended implementation order:

1. Finalize and validate the unified node catalogue and all required effect specifications.
2. Implement catalogue loading, schema validation and prerequisite graph model.
3. Implement persistent ownership/levels and permanent-currency transaction handling.
4. Implement purchase eligibility and purchase flow.
5. Implement refundable exclusive forks and dependent-path refund transactions.
6. Implement a centralized effect provider and integrate approved effects with gameplay systems.
7. Implement the tree UI, node details, currency display and lock explanations.
8. Add automated tests for data, purchases, saves, refunds and effects.
9. Run Godot CI/export validation.
10. Install and test the APK on Android before marking the feature user-tested.

Do not jump to effect integration while the relevant effect formulas or event hooks are still unresolved.

## 13. Explicitly unresolved decisions

Do not guess the following:

- Central Hub unlock cost and individual node costs.
- Exact permanent-currency source catalogue and earning amounts.
- Fortify repeatable cost progression and diminishing-return formula.
- Global percentage damage-reduction formula, ordering and cap (if any).
- Critical-hit implementation-level integration and tests; the approved provisional Ember formula is recorded in Section 16.
- Combo timing/state and combo-step details.
- Scoring formula and score-modifier order.
- High-stack threshold and evaluation timing.
- Overhealth temporary Shield behavior and interaction with existing Shield.
- Timed-buff clock/pause/stack/refresh rules.
- Final tree layout/zoom interaction beyond the readability and Android requirements.
- Save migration details and backward compatibility implementation.

Each unresolved item must be resolved by an explicit design decision before implementation depends on it.

## 14. AI/developer handoff rules

Any AI or developer assisting with this system must:

- Read this specification and `meta_upgrade_node.md` before proposing or implementing changes.
- Treat the repository documents as the current source of truth, not older chat summaries or uncommitted proposals.
- Preserve the shared CSV schema exactly.
- Never invent node costs, effects, formulas, prerequisites, caps, currency conversions or refund exceptions.
- Clearly label proposals versus approved decisions, implemented code, CI-validated behavior and Android-user-tested behavior.
- Ask the project owner before changing approved node data or making a major gameplay/economy decision.
- Update the catalogue and this specification when an owner-approved rule changes.
- Keep `main` untouched and work on `feature/tertistopia-foundation` unless the owner directs otherwise.

---
**Current implementation status:** Design documentation only. The full Meta Upgrade purchase/economy/persistence/refund/effect system is not yet implemented or validated in-game.


## 15. Tempest-specific approved decisions

The project owner has approved the Storm Surge decisions recorded in [tempest_branch_decisions.md](tempest_branch_decisions.md):

- Storm Surge damage applies to **both reaction damage and line-clear damage**.
- Storm Surge has **unlimited stacks**; no base maximum stack cap exists.
- Each stack has its own independent 10-second timer. Timers use gameplay time and **pause while gameplay is paused or suspended**.
- Unexpired stacks and their remaining timers persist across wave transitions; all stacks are cleared at battle end.
- SS-01 increases the per-stack bonus from +5% to +7% for both damage scopes.
- SS-12 (Surge Capacitor)'s former +2 maximum-stack-cap effect is obsolete. Keep SS-12 in its existing position, but leave its replacement effect TBD until the full node set is complete. It must not enforce a stack cap.

Implementation must test both damage scopes, unlimited stacking, independent timers, pause/resume, wave persistence and battle-end cleanup. These are approved design rules, not implemented gameplay. The full Tempest node catalogue and remaining implementation details must be integrated and validated separately.

## 16. Ember-specific mechanics contracts

These owner-approved rules are authoritative for the Ember branch. They describe design behavior only; they do not claim that the corresponding combat systems are implemented.

### 16.1 Inferno repeatable progression

For each owned Inferno level L (L ≥ 1), add the following percentage points to reaction \`attack_bonus_percent\`:

\`level_bonus(L) = 6% * (0.90^(L - 1))\`

The total bonus is the sum of the contributions for levels 1 through the owned level. Examples: L1 = 6.00%, L2 = 5.40%, L3 = 4.86%, L4 = 4.374%. Purchase-cost progression remains TBD and must not be inferred from the effect curve.

### 16.2 Critical-hit design formula (provisional)

- Baseline critical multiplier: \`1.5\` (150% of pre-critical event damage).
- Applicable critical-damage percentage bonuses add together as percentage points:
  \`crit_multiplier = 1.5 + (sum(crit_damage_bonus_pct) / 100)\`.
  For example, +15% and +20% critical damage produce a multiplier of 1.85.
- Compute the event's base damage first and floor according to its base formula. Reaction damage uses \`floor(B * A * P * M)\`; line-clear damage uses its approved line-clear formula and floor.
- Roll once per damage event against applicable additive critical-hit chance, clamped to [0%, 100%]. One AoE event has one shared critical result for all targets.
- On a critical hit, calculate \`floor(base_event_damage * crit_multiplier)\`. Apply enemy resistance/weakness/affinity and other downstream damage steps afterward.
- Critical hits do not recursively cause another critical roll or trigger bonus-damage chains.
- Chance bonuses add within their applicable reaction, line-clear or general scope. Critical-damage bonuses add together.
- This is an approved design formula but remains **provisional pending implementation-level critical-hit specification and tests**. Do not activate critical-hit nodes using guessed integration behavior.

### 16.3 Enemy outgoing-attack reductions

IF-07 Scorching Gale applies a separate 10% next-attack reduction (factor 0.90). Existing Attack Weaken remains a distinct 25% reduction (factor 0.75). If both are active for the same enemy attack action:

\`reduced_enemy_attack = floor(base_attack_damage * weaken_factor * scorching_gale_factor)\`

Use factor 0.75 when Attack Weaken is active, otherwise 1.0. Use factor 0.90 when Scorching Gale is active, otherwise 1.0. Multiply the factors; do not add the percentages. Floor once after all enemy-side percentage reductions, then pass the result to player-side flat DR, Shield absorption and HP damage (minimum 0). Consume both effects after that enemy's single attack action. Scorching Gale refreshes without stacking and does not suppress settlement counters.

### 16.4 Timed reaction-damage buffs

EM-13, IF-02, IF-10 and IF-15 each maintain an independent gameplay-time timer. A retrigger refreshes only that source's timer to its full duration. Multiple different active reaction-damage buffs add percentage points within reaction attack bonus A; they do not multiply each other or mutate base stats. Timers pause during gameplay pause/suspension and are cleared at battle end. These sources are battle-scoped and do not survive battle end.

### 16.5 Heat, settlement and bonus-damage boundaries

- Heat is battle-scoped, capped at 5, and reset at battle end. Generation: IF-01 +1 per reaction; IF-10 +1 per reaction-triggering settlement; IF-12 +1 per Burn tick per enemy; IF-15 up to +2 at each Wave 2+ start.
- IF-04 consumes all 5 Heat when triggered and can trigger once per battle. IF-13 grants +4% line-clear damage per Heat, up to +20%. IF-16 checks for at least 3 Heat but does not consume it.
- Finish all effects caused by a player settlement before campaign wave progression or next-wave enemy initialization. Preserve reaction-before-line-clear ordering.
- Bonus damage resolves as a separate, non-recursive event after its origin event and required formation compaction. It cannot trigger reactions, statuses or other bonus-damage nodes.
- Single-settlement effects are consumed at the end of their designated settlement even if their qualifying event does not happen.
- IF-14 triggers once per surviving status-recipient enemy for each reaction event, after reaction damage, status application and formation compaction.
- SD-09 only refreshes an existing Slow/Skip suppression token on a non-boss target after a reaction critical hit. It does not create or stack tokens; Boss immunity remains unchanged.
- Ember flat Shield grants are absolute amounts and expire after the next single enemy attack action.

