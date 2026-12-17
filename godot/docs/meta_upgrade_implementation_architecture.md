# Meta Upgrade Implementation Architecture

**Status:** Architecture baseline prepared for owner review. This document defines the intended implementation boundaries and sequencing. It does not claim that the systems below are implemented.

**Scope:** Native Godot 4.3 Android game. Meta Upgrade tree has 298 approved design positions across Central Hub, Tides, Tempest, Ember and Verdant. Permanent-currency purchases, ownership persistence, refunds and gameplay effects are not yet implemented.

## 1. Architecture goals

1. One shared progression system for all five branches; no branch-specific purchase or save implementations.
2. Data-driven node definitions. Node IDs are permanent identifiers; display names may change without breaking saves.
3. Typed, deterministic effects. Never execute effect-description text as code or parse gameplay behavior from prose.
4. A single authoritative owner of permanent currency and Meta Upgrade ownership.
5. A single service validates purchases, repeatable levels, specialization locks and refunds.
6. Gameplay systems consume a derived upgrade snapshot and explicit gameplay events; they do not inspect UI state or query the tree directly.
7. UI is a client of the service. It cannot mutate currency, ownership or fork state directly.
8. All operations are testable headlessly before Android integration.

## 2. Current baseline and gaps

The current branch contains an early tree-only implementation:

- `meta_upgrade_catalogue.gd` builds a partial catalogue with reserved placeholders.
- `meta_upgrade_screen.gd` displays branches and node descriptions but has no purchase, ownership, cost or refund controls.
- `test_meta_upgrade_tree.gd` still validates the earlier 291-position/44-node Hub target.
- The approved design documents now contain 298 rows: Central Hub 51, Tides 57, Tempest 57, Ember 64 and Verdant 69.
- The runtime script does not yet contain all 298 definitions or the approved prerequisite graph and effect payloads.
- Purchase costs and repeatable cost curves remain unspecified.
- Permanent-currency earning/reward settlement is not yet a complete implemented system.
- No save schema or Meta Upgrade persistence service exists.

**First implementation gate:** reconcile runtime catalogue and tests with the approved 298-node documents before adding purchases. Do not use the old generated placeholder counts as authoritative.

## 3. High-level component map

```text
MetaUpgradeScreen
      |
      v  requests / read-only view models
MetaUpgradeService ---------------- MetaUpgradeProfileStore
      |                                      |
      | validates transactions               | load / save / migrate
      v                                      v
MetaUpgradeProfile <------------------- Save data
      |
      v
MetaUpgradeEffectResolver
      |
      +---- Static Upgrade Snapshot (run/battle setup)
      |
      +---- MetaUpgradeRuntime (event-driven effects)
                    |
                    v
             Gameplay Event Boundary
                    |
          +---------+----------+
          |                    |
    CombatEncounterSession   TetrisSession
          |                    |
     CombatEngine         Board / line clear
```

The diagram is a responsibility map, not a claim that these classes already exist.

## 4. Proposed modules and responsibilities

### 4.1 `MetaUpgradeDefinition`

Immutable definition for one node:

- `id`: stable unique string.
- `branch_id`: hub, tides, tempest, ember or verdant.
- `display_name`, `description`, `node_type`.
- `prerequisite_ids`: all prerequisite node IDs; multiple entries mean all are required unless an explicit rule says otherwise.
- `specialization_id`: none, basalt_bulwark, living_spring, storm_surge, chrono_coil, inferno_focus, spark_discipline, golden_harvest or eternal_roots.
- `refund_policy`: non_refundable or refundable_branch_choice.
- `cost_model_id`: unresolved until owner-approved costs exist.
- `effects`: array of typed `MetaUpgradeEffectDefinition` records.
- `design_status`: approved, pending_details or unavailable_for_purchase.

The display description is for people. Gameplay reads only typed effects. A node with no complete typed effect or cost definition can be displayed but cannot be purchased or applied.

### 4.2 Catalogue and validation

Proposed modules:

- `MetaUpgradeCatalogue`: loads definitions and indexes them by ID and branch.
- `MetaUpgradeCatalogueValidator`: validates data at startup/tests.

Required validation:
- Exactly 298 approved node IDs in the current design snapshot: Hub 51, Tides 57, Tempest 57, Ember 64, Verdant 69.
- No duplicate or empty IDs.
- Every prerequisite resolves to an existing ID, except explicitly documented external Central Hub prerequisite links that remain TBD.
- No prerequisite cycles.
- Every fork has exactly the intended competing specialization and lock relationship.
- Repeatable nodes are explicitly marked and have a defined level/cost policy before purchase is enabled.
- Effects use supported operation/trigger identifiers and valid parameters.
- No pending-design node is purchasable.
- Counts are derived from loaded data, never hard-coded in UI.

**Data-source policy:** the approved node table in `godot/docs/meta_upgrade_node.md` remains the human-readable design authority during architecture work. Before purchase implementation, create a machine-readable runtime catalogue generated from a structured node-data source and add a parity validator so the documentation and runtime catalogue cannot silently drift. Do not hand-maintain two independent 298-row catalogues. The runtime format and generator are an implementation task, not decided by parsing Markdown at game runtime.

### 4.3 `MetaUpgradeProfile`

Serializable player progression state. Store facts, not calculated bonuses:

- `profile_schema_version`.
- `owned_levels`: node ID → integer level. Single-purchase nodes use 0 or 1.
- `chosen_specializations`: branch/fork group → chosen fork node ID.
- `permanent_currency_balance`: owned permanent-currency balance, unless the later economy architecture establishes a single shared wallet service.
- `transaction_sequence` or equivalent save revision for safe writes.

Do not store derived attack bonuses, max HP, speed multipliers, active combat timers or temporary run effects in the permanent profile. Recalculate those from ownership when a run/battle is created.

Do not use display names as keys. Do not store run gold in this profile; run gold is run-scoped and is never used for Meta Upgrade purchases.

### 4.4 `MetaUpgradeProfileStore`

Owns persistence only:

- Save under `user://` using a versioned, documented format.
- Validate data on load; reject or safely recover malformed/incompatible records rather than silently granting upgrades.
- Write to a temporary file, flush/close, then replace the previous save.
- Keep a last-known-good backup before replacing a valid profile.
- Migrate explicitly from older schema versions.
- Never save derived runtime effects.
- Expose load/save results to the service; UI must not write files.

The exact filename, serialization format and backup retention policy can be selected during implementation. Save data should remain small; do not serialize the full node catalogue into each profile.

### 4.5 `MetaUpgradeService`

The sole transaction authority. It receives requests and returns structured results; it does not own screen nodes or combat objects.

Read APIs:
- get_profile_snapshot()
- get_node_state(node_id)
- get_branch_state(branch_id)
- get_available_purchase_options(node_id)
- get_refund_preview(fork_node_id)

Write APIs:
- purchase_node(node_id)
- refund_specialization(fork_node_id)

Every write follows one transaction:
1. Validate profile is loaded and writable.
2. Resolve node by stable ID.
3. Validate node is fully approved and purchasable.
4. Validate prerequisites and required branch/keystone progression.
5. Validate repeatable level and cost model, if applicable.
6. Validate sufficient permanent currency.
7. Validate specialization choice/lock constraints.
8. Calculate the complete resulting profile and balance without mutating live state.
9. Persist the new profile successfully.
10. Only after persistence succeeds, publish the new in-memory profile and emit a transaction result.

If persistence fails, ownership and currency remain unchanged. Prevent duplicate double-taps from charging twice by serializing transactions and using a transaction/revision guard.

### 4.6 Purchase and refund rules

- Meta Upgrade purchases consume permanent currency only. Run gold is never accepted.
- Single nodes can be purchased once.
- Repeatable nodes increment owned level; exact price curves and diminishing-return formulas must come from approved node/cost data, never guessed.
- All prerequisites must be owned before purchase.
- A specialization fork is mutually exclusive with its competing fork.
- The first successful fork purchase records the chosen specialization and locks the opposing fork and its dependent nodes.
- Ordinary nodes and repeatable levels are non-refundable.
- Refunding a branch-defining specialization returns 100% of the purchase cost for that fork and all dependent nodes in the locked path; it restores the competing specialization path.
- Independent nodes outside the locked path remain owned.
- Refund preview must list every node and the exact currency total before confirmation.
- The service must derive dependents from the validated prerequisite graph, not hard-coded branch lists.
- Do not invent purchase prices. Purchase remains disabled until costs are approved.

### 4.7 `MetaUpgradeEffectDefinition` and resolver

Use a typed, declarative effect model. Do not run arbitrary scripts, expressions, eval strings or prose descriptions.

A typed effect record should include:
- `effect_id`: stable identifier.
- `operation`: stat_add, stat_percent, flat_grant, current_value_percent_add, current_value_flat_add, conditional_modifier, trigger_reward, timed_modifier, counter_trigger or a specifically registered operation.
- `trigger`: passive, run_started, battle_started, wave_started, piece_settlement_completed, reaction_resolved, line_clear_resolved, enemy_attack_resolved, enemy_defeated, battle_won, battle_lost, node_cleared, player_revived or currency_awarded.
- `scope`: permanent_profile, run, battle, wave, settlement, reaction_event, enemy_attack_action or next_battle.
- `target`: player, enemy, leftmost_living_enemy, all_living_enemies, currency_source, inventory_capacity or a typed gameplay target.
- `parameters`: validated numeric/enum values.
- `stacking_group`, `duration_seconds`, `refresh_policy`, `expiry_boundary`, and `snapshot_policy` when relevant.

The resolver produces:
1. **Static snapshot:** permanent stats and run-start values calculated from owned upgrades, such as Max HP, base falling-speed modifiers, inventory capacity and starting run gold.
2. **Event-driven effects:** temporary buffs, counters, conditional effects, healing, Shield operations and source-scoped currency modifiers.
3. **Derived read-only values:** aggregated percentages and flat bonuses, with formulas applied by the owning gameplay subsystem.

Every operation must have a named handler and unit tests. Unknown operation IDs are validation errors, not ignored effects.

### 4.8 Shield and healing operation compatibility

Keep the existing approved distinctions. Never collapse these into a generic “Shield percent” or “heal amount” field.

Shield operations:
- Flat Shield grant.
- Percentage of Max HP Shield grant.
- Reaction-base Shield percentage bonus.
- Current-Shield amplification: `S_new = S_current + floor(S_current * p / 100)`.
- Additive modification to currently held Shield: `S_new = S_current + flat_amount`.

Current Shield amplification/addition does not create Shield from zero unless the node explicitly defines a grant. Current-Shield modifications preserve the existing expiration boundary. Standard Shield expires after the next single enemy attack action; it does not carry between waves.

Healing operations:
- Percentage bonuses sum before base-heal multiplication and flooring.
- Flat healing bonuses are added after percentage multiplication/flooring.
- Clamp final healing to missing HP.
- Evaluate all threshold conditions against the shared event snapshot specified by the mechanic.
- Secondary healing does not recursively trigger the same healing event.

### 4.9 `MetaUpgradeRuntime` and gameplay adapters

One runtime context per active run; no static global mutable upgrade state.

At run start:
- Build a static snapshot from permanent ownership.
- Apply Max HP and starting values before the first battle.
- Initialize run-scoped counters and modifiers.

At battle start:
- Create battle-scoped state and counters.
- Apply battle-start effects.
- Reset battle-only counters at battle end, including defeat.

At wave start:
- Use one shared pre-wave HP snapshot.
- Expire Shield carried from the previous wave before new wave Shield grants.
- Evaluate all wave-start thresholds against the same snapshot.
- Aggregate simultaneous wave-start Shield grants into one grant.
- Complete prior settlement before initializing the next wave.

At settlement:
- Deliver one structured settlement event after the complete settlement pipeline.
- Increment shared battle-wide settlement counters exactly once per player piece settlement, across waves.
- Do not let an effect count the same settlement through multiple signals.

At run end:
- Clear all run/battle/wave/next-battle temporary state according to each effect's specified expiry.
- Persist permanent-currency awards through the wallet/economy service only.

### 4.10 Gameplay event boundary

Proposed event payloads should be immutable snapshots with stable IDs and explicit scopes. Minimum event contracts:

- RunStarted / RunEnded.
- BattleStarted / BattleWon / BattleLost.
- WaveStarted (wave index and pre-wave HP snapshot).
- PieceSettlementStarted / PieceSettlementCompleted (settlement ID, piece ID/type, line count, reaction event IDs).
- ReactionResolved (reaction ID/key, participants, damage result, surviving targets, applied statuses, healing and Shield result).
- LineClearResolved (settlement ID, lines cleared, base/final damage).
- EnemyAttackResolved (enemy ID, attack action ID, raw/final damage, Shield absorbed, HP damage).
- EnemyDefeated (enemy ID and formation position).
- NodeCleared (node ID/type and run/battle context).
- PlayerRevived.
- CurrencyAwarded (source, currency type, base amount, percentage modifiers, final amount).

Use event IDs to make once-per-event effects idempotent. Event payloads should contain precomputed facts and snapshots; effect handlers should not re-query mutable board/formation state to reconstruct what happened.

## 5. Mandatory settlement ordering and existing campaign issue

Current source order is:
1. Tetris places the piece.
2. Tetris resolves reactions and emits `reactions_resolved`.
3. Combat resolves reaction damage immediately.
4. Enemy defeat can cause `CombatEncounterSession` to load the next wave immediately.
5. Tetris then clears lines and emits `piece_locked`.
6. Combat advances enemy settlement counters and Burn.

This means a reaction can defeat the last enemy and load the next wave before that same piece's line clear and remaining settlement effects have completed.

**Required architecture correction before integrating event-driven Meta Upgrades:** make settlement resolution a transaction/barrier. The campaign coordinator may record that the current wave has been cleared, but must defer wave advancement until the complete player settlement has finished. The required order remains:
1. Lock/place piece.
2. Resolve all reactions and their immediate effects.
3. Clear lines and resolve line-clear effects.
4. Resolve all settlement-scoped bonus damage, rewards, buffs and counters in the approved order.
5. Advance enemy settlement counters/Burn as specified.
6. Emit PieceSettlementCompleted.
7. Only then, if the formation is empty, finish the battle or initialize the next wave.

This preserves the approved reaction-before-line-clear rule and prevents wave-start effects from interleaving with the prior settlement. The settlement coordinator should be implemented/tested as a gameplay foundation task, not hidden inside the Meta Upgrade service.

## 6. UI integration contract

The Meta Upgrade screen remains presentation-only.

It reads:
- Branch and node definitions.
- Owned level.
- Cost and purchase availability.
- Prerequisite state.
- Locked/unlocked specialization state.
- Refund preview.
- Permanent-currency balance.

It requests:
- Purchase node.
- Refund specialization.

It never:
- Changes the balance directly.
- Marks nodes owned directly.
- Decides whether prerequisites are satisfied.
- Calculates refund totals independently.
- Saves progression itself.

UI states should distinguish:
- Available to inspect.
- Locked by prerequisites.
- Design/cost pending.
- Purchasable.
- Owned (level shown for repeatables).
- Locked by competing specialization.
- Refundable specialization.
- Transaction failed/save failed.

Until costs and effects are fully defined, show the node as design-complete or pending as appropriate, but keep purchase disabled.

## 7. Save schema and recovery

Initial proposed profile shape:

```json
{
  "schema_version": 1,
  "revision": 0,
  "permanent_currency_balance": 0,
  "owned_levels": {
    "soul_vessel": 1,
    "fortify": 2
  },
  "chosen_specializations": {
    "tides": "basalt_bulwark"
  }
}
```

This is an illustrative schema, not an existing save file. Store no display names or derived bonuses. The actual permanent-currency owner may be a shared wallet service; if so, the profile stores only the wallet reference/state required by that economy design and must not duplicate balances.

On load, validate node IDs, levels, fork exclusivity, currency non-negativity and schema version. Unknown IDs must be handled through an explicit migration/recovery policy; never silently convert them to another node.

## 8. Implementation sequence and gates

### Phase A — Catalogue reconciliation
- Replace old placeholder-count assumptions with the approved 298-node design.
- Validate IDs, branch counts, prerequisite DAG, fork paths and repeatable markers.
- Define machine-readable typed effects and mark incomplete effects/costs as unavailable for purchase.
- Add parity checks between design documents and runtime catalogue.

**Gate:** all 298 definitions load; graph tests pass; no purchase path exists yet.

### Phase B — Profile and persistence
- Implement profile model, versioned store, atomic writes, backup and migration tests.
- Load profile before entering Meta Upgrade UI.
- No purchase controls until a valid profile can round-trip safely.

**Gate:** save/load/reload tests preserve ownership, fork state and balance exactly.

### Phase C — Purchase/refund service
- Implement service transaction model, prerequisites, single/repeatable purchases, fork lock, refund preview and dependent refund.
- Keep cost model unresolved until owner approves prices.
- Add a test wallet interface; connect the real permanent-currency economy only after its reward sources are defined.

**Gate:** purchase/refund unit tests pass; persistence failure cannot charge currency or grant ownership.

### Phase D — Static effect snapshot
- Implement permanent stat aggregation and run-start snapshot.
- Integrate Max HP, falling speed, starting gold and inventory capacities only where the owning gameplay systems exist.

**Gate:** effect aggregation tests prove exact totals and no duplicate application across waves/battles.

### Phase E — Event-driven effects
- Fix settlement barrier first.
- Add event adapters and effect handlers in small mechanic groups: HP/healing, Shield, damage/speed, counters/timed buffs, currency/rewards, inventory/revival.
- Implement Tides/Tempest/Ember/Verdant shared systems once, not once per node.

**Gate:** deterministic unit and integration tests for each effect family; no event recursion or duplicate triggers.

### Phase F — UI and Android validation
- Bind tree screen to read-only service view models.
- Add purchase confirmation, fork consequence preview as specified, and refund preview/confirmation.
- Verify touch layout, scrolling, long node names and 298-node navigation on Android.

**Gate:** CI green, then user Android tests for browse, purchase, reload, fork lock, refund and currency display.

## 9. Test strategy

Required test layers:
1. Catalogue: 298 count, unique IDs, all branch totals, prerequisite resolution, DAG acyclic, fork exclusivity, repeatable definitions.
2. Profile: defaults, serialization, round-trip, schema migration, corrupt-save recovery, backup restoration.
3. Service: valid/invalid purchase, insufficient currency, duplicate purchase, repeatable levels, fork choice, dependent lock, exact 100% refund, independent node retention, persistence failure rollback.
4. Resolver: additive percentages, flat-after-percent ordering, floors, clamps, scopes and source filters.
5. Effects: shared counters, event idempotency, timer pause/refresh/expiry, snapshots, Shield expiry, no recursion.
6. Integration: settlement barrier, reactions before line clear, wave transition after settlement, shared HP/Shield and board/queue continuity.
7. UI: locked/owned/pending/fork states, cost display, refund preview and failure feedback.
8. Android: actual APK install and touch/navigation checks; CI export alone is not Android validation.

## 10. Explicitly unresolved — do not invent

- Purchase prices for all nodes.
- Repeatable purchase cost progression and any node-specific level caps.
- Final machine-readable effect schema and full typed effect payloads for all 298 nodes.
- Permanent-currency earning/reward source contracts and shared wallet ownership.
- Any effect whose gameplay dependency is not yet implemented (for example critical hits, line-clear damage, inventory systems, revive flow, map node rewards or timed buffs).
- External Hub prerequisite edges explicitly marked TBD.
- Save filename/format/backup retention details.

These are implementation gates, not permission to invent balance or silently simplify approved node effects.

## 11. Current implementation status

| Area | Status |
| --- | --- |
| Five-branch design catalogue | Documented; 298 rows |
| Existing tree UI shell | Partially implemented; placeholder catalogue data |
| Runtime 298-node catalogue | Not implemented |
| Typed effect definitions/resolver | Not implemented |
| Profile/ownership model | Not implemented |
| Permanent-currency wallet integration | Not implemented |
| Save/load/migration | Not implemented |
| Purchase/refund service | Not implemented |
| Gameplay event adapters | Not implemented |
| Settlement barrier / deferred wave advance | Known required foundation fix; not implemented |
| Android Meta Upgrade testing | Not performed |

**No purchase, save, currency or gameplay-effect implementation is authorized by this architecture document alone.** Implement each phase only after its data contracts are sufficiently defined and the owner approves any unresolved balance/design decisions.
