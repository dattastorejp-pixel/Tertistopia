# Meta Upgrade Node Catalogue

**Status:** Design reference; not implementation authorization.  
**Branch:** `feature/tertistopia-foundation`  
**Master schema:** One shared 10-column schema is used by Central Hub, Tides, Tempest and Ember. Every node appears once in the unified table below.

## Canonical CSV schema

The unified table below uses this one header: `node_id, branch, node_name, node_type, effect, prerequisite_ids, refundable, specialization_path, design_rationale, design_status`.

- `node_id`: stable unique identifier.
- `branch`: `central_hub`, `tides`, `tempest` or `ember`.
- `node_name`, `node_type`, `effect`: approved node identity and behavior.
- `prerequisite_ids`: semicolon-separated node IDs; `TBD (Central Hub)` means the external Hub connection is intentionally unresolved.
- `refundable`: `true` only for the refundable exclusive fork choices in Tides, Tempest and Ember.
- `specialization_path`: `none`, `basalt_bulwark`, `living_spring`, `storm_surge`, `chrono_coil`, `inferno_focus` or `spark_discipline`.
- `design_rationale`: implementation dependencies, timing/calculation rules, provisional status explanations, fork locks and balance warnings. This field preserves branch-specific detail without changing the shared schema.
- `design_status`: `approved_original`, `approved_expansion`, `approved_existing`, `approved`, `proposed`, or `provisional`.

All Meta Upgrade purchases use permanent currency only. Run gold is separate and must never be used for Meta Upgrade purchases. Costs remain TBD and are not invented here.

## Branch summaries and detailed rules

## Central Hub — 51 nodes

The Central Hub contains 44 one-time, non-refundable nodes plus a standalone seven-node Tetromino Affinity cluster. The original 44 nodes retain their existing prerequisite chains. All seven affinity nodes are independent Repeatable upgrades with no prerequisites, no specialization path, and no connections to other Hub nodes.

## Tides — 57 nodes

Tides consists of 2 prerequisite nodes, 1 Grand Keystone, 12 shared-trunk nodes (including Fortify), 2 refundable exclusive fork choices, and 20 nodes in each specialization.

### Tides-wide locked mechanics

- `tidal_resilience` and `tidal_ward` have configurable/TBD Central Hub prerequisite links.
- `basalt_bulwark` and `living_spring` both require S3 (`Forking Current`). Buying either locks the opposite fork and its 20 dependent nodes. The fork purchase is refundable for 100% of its purchase cost; dependent-path refunds follow the approved shared refund rule.
- Fortify and S4–S11 are optional relative to reaching S3 and choosing a specialization.
- S6 uses a battle-wide player piece-settlement counter: count every player piece settlement across all waves of the battle; reset only when the battle ends.
- S2 and S7 percentage bonuses are additive within their respective calculations: sum percentage bonuses, multiply the base amount, floor, then apply flat bonuses. Healing is clamped to missing HP.
- Capture one `pre_wave_hp` snapshot immediately before any wave-start healing. Evaluate every wave-start HP threshold against that same snapshot before applying eligible healing. Clamp aggregate wave-start healing to Max HP minus `pre_wave_hp`.
- Capture one `pre_reaction_hp` snapshot immediately before reaction-event healing effects. S10, LS-15 and LS-20 thresholds use this shared snapshot. Process each reaction event once; secondary healing and Shield grants cannot recursively trigger the same event.
- Shield expires immediately after the next single enemy attack action and never persists across attacks or waves. LS-13 and LS-20 Shield amounts from the same reaction event are combined into one `apply_shield()` call. Separate events preserve normal Shield replacement behavior.
- Shield effects must distinguish flat grants (for example, `+8 Shield`), Max-HP-based percentage grants (for example, `+10% Max HP` as Shield), percentage bonuses to a defined base reaction-Shield amount, and amplification of currently held Shield. These are separate operations and must not be conflated. Current-Shield amplification uses `new_shield = current_shield + floor(current_shield * amplification_percent / 100)`; if no Shield is active, amplification has no effect. Existing expiration rules remain in force.
- LS-13 calculates healing after all applicable percentage and flat healing bonuses but before the Max HP clamp: `overheal = max(0, calculated_reaction_heal_before_MaxHP_clamp - missing_HP)`; `converted_shield = min(12, floor(overheal / 2))`.
- Percentage damage-reduction nodes are provisional until the global percentage-DR stacking formula is implemented and approved: Tidal Ward, Tidal Core's DR component, Fortify, S5, S9, S11, Basalt Bulwark, BB-03, BB-05, BB-10, BB-13, BB-19 and LS-10.
- BB-16 and LS-12 are not hard-dependent on S6. Their enhancement effects remain inactive until S6 is purchased; the UI should explain this dependency.
- Flat damage reduction from BB-04, BB-17 and BB-20 can total 11 while Shield is active. Preserve the balance-testing warning, particularly for low-damage attacks and BB-18.

## Tempest — 57 nodes

**Status:** Owner-reviewed design catalogue. This section records the complete Tempest node set using the same 10-column schema as Central Hub and Tides. The three Storm Surge decisions are owner-approved. SS-12's replacement effect remains TBD pending completion of the full node set.

Tempest contains 2 prerequisites, 1 Grand Keystone, 12 shared-trunk/optional nodes (including Gale), 2 mutually exclusive refundable specialization choices, and 20 dependent nodes in each specialization. The external Central Hub prerequisite links for Swift Flow and Quick Hands remain unresolved; no Hub IDs are invented.

### Tempest-wide rules

- Storm Surge's damage bonus applies to **both reaction damage and line-clear damage**.
- Storm Surge has **unlimited stacks**. No base maximum stack cap exists.
- Each stack has its own independent 10-second gameplay-time timer. Timers pause while gameplay is paused or suspended.
- Unexpired stacks and timers persist across wave transitions. All stacks/timers clear at battle end.
- Base Storm Surge grants one stack per player settlement that clears at least one line; clearing multiple lines in one settlement still grants one base stack.
- SS-01 changes the bonus from +5% to +7% per active stack, applying to both damage scopes.
- SS-12 Surge Capacitor's former +2 maximum-stack-cap effect is obsolete. Keep its ID, name, lane position and prerequisite; replacement effect is TBD. It must not impose a cap.
- The settlement-resolution boundary applies: all effects caused by a player piece settlement finish before wave progression or next-wave enemy initialization. Preserve reaction-before-line-clear order.
- All flat Shield amounts are absolute values. Do not reinterpret them as Max-HP percentages or reaction-base percentage bonuses.
- Bonus-damage nodes do not recursively trigger reactions, statuses, or other bonus-damage nodes unless an effect explicitly says otherwise.
- Costs are TBD; do not invent them.

## Ember — 64 nodes

**Status:** Owner-approved branch design. Ember contains 3 prerequisite nodes, 1 Grand Keystone, 18 shared post-Keystone nodes (including Inferno), 2 mutually exclusive refundable specialization choices, and 20 dependent nodes in each specialization.

### Ember topology and fork rules

- Prerequisite chain: \`ember_grasp\` → \`firelight\` → \`conflagration\` → \`ember_soul\`.
- The shared post-Keystone spine is \`ember_soul\` → EM-01 → EM-03 → EM-06 → EM-10 → EM-14 → EM-17. Other shared nodes, including Inferno, remain optional to reaching either fork.
- \`inferno_focus\` and \`spark_discipline\` both require EM-17. They are mutually exclusive and refundable for 100% of their purchase cost; each locks the opposite fork and its 20 dependent nodes.
- Inferno Focus contains IF-01–IF-20. Spark Discipline contains SD-01–SD-20. Both specializations have two non-exclusive internal lanes; both lanes are required for their capstone according to the prerequisite graph.
- The external Central Hub prerequisite for \`ember_grasp\` remains TBD/configurable. No Hub node ID is invented.

### Ember-wide mechanics

- **Inferno diminishing returns:** repeatable level L contributes \`6% * (0.90^(L - 1))\` percentage points to reaction \`attack_bonus_percent\`. Contributions from all owned levels are summed. Level 1 is 6%; level 2 is 5.4%; level 3 is 4.86%. Purchase costs remain TBD.
- **Heat:** battle-scoped resource with a maximum of 5 charges; resets at battle end. IF-01 grants 1 per reaction; IF-10 grants 1 per reaction-triggering settlement; IF-12 grants 1 per Burn tick per enemy; IF-15 grants up to 2 at each Wave 2+ start. IF-04 consumes all 5 once per battle when its trigger is met. IF-13 uses current Heat for line-clear damage; IF-16 checks Heat without consuming it.
- **Timed damage buffs:** EM-13, IF-02, IF-10 and IF-15 each own an independent gameplay-time timer. Retriggering refreshes that source to its full duration rather than creating duplicate timers. Timers pause while gameplay is paused or suspended and clear at battle end. Different active reaction-damage bonuses stack additively within reaction attack bonus A. Their effects do not mutate base stats.
- **Settlement boundary:** finish all effects from a player piece settlement before advancing the campaign or initializing the next wave. Preserve placement → reaction resolution → line clearing. Single-settlement buffs are consumed at the end of their specified next settlement even if their qualifying event does not occur.
- **Bonus damage:** resolve as separate post-origin damage events after the originating damage/status and required formation compaction. Ember bonus damage does not recursively trigger reactions, statuses or other bonus-damage nodes. Leftmost-target effects select from surviving enemies after compaction; AoE effects use the surviving target set defined for that event.
- **IF-07 Scorching Gale:** Wind (S) reactions gain +12 percentage points to reaction attack bonus and apply a separate 10% next-attack reduction (factor 0.90) to hit enemies. Existing Attack Weaken remains 25% (factor 0.75). If both affect the same enemy attack, calculate \`floor(base_attack_damage * 0.75 * 0.90)\`; floor once after both enemy-side percentage reductions, then apply player-side flat DR, Shield and HP resolution. Both effects are consumed after that enemy's next attack action. IF-07 does not suppress counters and refreshes without stacking.
- **IF-14 Entropy Syphon:** +7 bonus damage once per surviving enemy that received Burn, Slow, Skip or Attack Weaken from that reaction event. For AoE, each qualifying surviving target receives one event; for single-target, only the surviving status recipient qualifies. Resolve after status application and formation compaction; no recursion.
- **SD-09 Chain Breaker:** on a reaction critical hit against a non-boss enemy already holding a pending Slow/Skip suppression token, refresh that existing token once without stacking. It creates no new token or status, and preserves full Boss immunity and the existing shared single-token rule.
- **Critical hits (provisional pending implementation-level specification):** baseline critical multiplier is 1.5. Add all applicable critical-damage percentage bonuses as percentage points: \`crit_multiplier = 1.5 + (sum(crit_damage_bonus_pct) / 100)\`. Calculate and floor the event's base damage first. Roll once per damage event against additive critical chance clamped to 0–100%; an AoE event shares one critical result across all targets. On a critical hit, calculate \`floor(base_event_damage * crit_multiplier)\`, then apply downstream enemy resistance/weakness/affinity. Critical hits do not recursively trigger critical rolls or bonus-damage chains. This formula is approved design but remains provisional until the critical-hit system's implementation-level contract is finalized.
- **Critical-hit scope:** chance bonuses sum additively within their applicable reaction, line-clear or general scope; critical-damage bonuses sum additively. The single event roll applies consistently to all targets of an AoE event.
- **Pause and battle lifecycle:** all Ember timed buffs use gameplay time and pause on pause/suspension. Heat and battle-wide counters reset at battle end; wave-scoped triggers follow their specified wave boundaries.
- **Shield:** flat Ember grants (EM-09, IF-08, SD-14) are absolute flat amounts and follow standard expiration after the next single enemy attack action. They are not Max-HP percentages, reaction-base percentage bonuses or current-Shield amplification.

### Ember validation snapshot

- 64 unique IDs: 3 prerequisites, 1 Grand Keystone, 18 shared post-Keystone nodes, 2 exclusive forks, 20 Inferno Focus nodes and 20 Spark Discipline nodes.
- The shared spine reaches both fork choices; optional shared nodes do not block fork access.
- Forks are mutually exclusive and refundable; internal specialization lanes converge at their respective capstones.
- The approved Inferno formula and corrected IF-07 stacking, IF-14 target count, SD-09 token behavior, timed-buff rules and critical-hit formula are recorded above.
- Critical-hit implementation remains provisional. All node costs remain TBD.
- Design only: no Ember gameplay code, purchase integration, persistence, refunds, CI validation or Android testing is claimed.

## Unified canonical node table

This is the single source-of-truth data table for all current branches. Rows are grouped by branch in this order: Central Hub, Tides, Tempest, Ember. The 10-column header appears once. Keep branch-specific mechanics and implementation notes in the detail sections above; do not create separate branch CSV tables.

```csv
node_id,branch,node_name,node_type,effect,prerequisite_ids,refundable,specialization_path,design_rationale,design_status
soul_vessel,central_hub,Soul Vessel,Single,+50 Max HP (all runs).,,false,none,Original approved Central Hub upgrade.,approved_original
sturdy_frame,central_hub,Sturdy Frame,Single,+10% incoming damage reduction.,,false,none,Original approved Central Hub upgrade.,approved_original
artisan_s_touch,central_hub,Artisan's Touch,Single,+20% permanent-currency gain from all sources.,,false,none,Original approved Central Hub upgrade.,approved_original
runner_s_breath,central_hub,Runner's Breath,Single,-10% base falling speed.,,false,none,Original approved Central Hub upgrade.,approved_original
second_wind,central_hub,Second Wind,Single,Revive once per run at 50% HP.,,false,none,Original approved Central Hub upgrade.,approved_original
wealth_seeds,central_hub,Wealth Seeds,Single,+10% starting run gold.,,false,none,Original approved Central Hub upgrade.,approved_original
packing_prowess,central_hub,Packing Prowess,Single,+3 Relic backpack slots.,,false,none,Original approved Central Hub upgrade.,approved_original
gear_vault,central_hub,Gear Vault,Single,+3 Tetris Equipment backpack slots.,,false,none,Original approved Central Hub upgrade.,approved_original
guardian_s_resolve,central_hub,Guardian's Resolve,Single,+5% healing received.,soul_vessel,false,none,Accepted Hub expansion.,approved_expansion
iron_constitution,central_hub,Iron Constitution,Single,+15 Max HP.,guardians_resolve,false,none,Accepted Hub expansion.,approved_expansion
combat_triage,central_hub,Combat Triage,Single,Restore 10% Max HP when a battle is won.,iron_constitution,false,none,Accepted Hub expansion.,approved_expansion
vitality_boon,central_hub,Vitality Boon,Single,+20 Max HP.,combat_triage,false,none,Accepted Hub expansion.,approved_expansion
overhealth,central_hub,Overhealth,Single,"Excess healing is stored as temporary Shield, absorbing incoming damage up to 10% of Max HP.",vitality_boon,false,none,Temporary Shield interaction requires implementation specification.,approved_expansion
shock_absorber,central_hub,Shock Absorber,Single,+5% incoming damage reduction.,sturdy_frame,false,none,Accepted Hub expansion.,approved_expansion
keen_focus,central_hub,Keen Focus,Single,+5% reaction damage.,sturdy_frame,false,none,Accepted Hub expansion.,approved_expansion
steady_hand,central_hub,Steady Hand,Single,+3% critical-hit chance.,keen_focus,false,none,Critical-hit system requires implementation specification.,approved_expansion
critical_power,central_hub,Critical Power,Single,Critical hits deal +20% damage.,steady_hand,false,none,Critical-hit system requires implementation specification.,approved_expansion
adrenaline_burst,central_hub,Adrenaline Burst,Single,"After clearing a line, deal +15% damage for 3 seconds.",critical_power,false,none,Timed buff system requires implementation specification.,approved_expansion
precision_strike,central_hub,Precision Strike,Single,+3% critical-hit chance.,adrenaline_burst,false,none,Critical-hit system requires implementation specification.,approved_expansion
warlord_s_fury,central_hub,Warlord's Fury,Single,"For every 50 Max HP missing, deal +2% damage, up to +10%.",precision_strike,false,none,Requires a defined missing-Max-HP damage calculation.,approved_expansion
clear_cascade,central_hub,Clear Cascade,Single,+5% score from line clears.,gear_vault,false,none,Scoring system requires implementation specification.,approved_expansion
combo_flow,central_hub,Combo Flow,Single,Combo timer lasts 0.5 seconds longer.,clear_cascade,false,none,Combo system requires implementation specification.,approved_expansion
combo_damage,central_hub,Combo Damage,Single,"While a combo is active, deal +3% damage per combo step, up to +15%.",combo_flow,false,none,Combo system and combo-step cap require implementation specification.,approved_expansion
ultra_clear,central_hub,Ultra Clear,Single,Clearing 4 lines at once instantly restores 5% Max HP.,combo_flow,false,none,Line-clear healing trigger.,approved_expansion
high_stack_guard,central_hub,High Stack Guard,Single,"While the stack is above half full, take 5% less incoming damage.",clear_cascade,false,none,High-stack threshold requires implementation specification.,approved_expansion
perfect_clear,central_hub,Perfect Clear,Single,A Perfect Clear (clearing the entire board at once) deals +20% damage.,high_stack_guard,false,none,Perfect Clear detection and damage event require implementation specification.,approved_expansion
quick_drop,central_hub,Quick Drop,Single,Soft-drop speed +25%.,gear_vault,false,none,Accepted Hub expansion.,approved_expansion
prospector_s_eye,central_hub,Prospector's Eye,Single,+8% run gold gained.,wealth_seeds,false,none,Accepted Hub expansion.,approved_expansion
battle_loot,central_hub,Battle Loot,Single,Run gold gained from winning battles increased by 10%.,prospectors_eye,false,none,Accepted Hub expansion.,approved_expansion
golden_stock,central_hub,Golden Stock,Single,+8% starting run gold.,wealth_seeds,false,none,Accepted Hub expansion.,approved_expansion
treasure_affinity,central_hub,Treasure Affinity,Single,+5% permanent-currency gain.,artisans_touch,false,none,Permanent-currency gain modifier.,approved_expansion
progression_mastery,central_hub,Progression Mastery,Single,+5% permanent-currency gain.,treasure_affinity,false,none,Permanent-currency gain modifier.,approved_expansion
gilded_edge,central_hub,Gilded Edge,Single,Run gold from all sources increased by 10%.,battle_loot;golden_stock,false,none,Run-gold modifier.,approved_expansion
organizer_s_trick,central_hub,Organizer's Trick,Single,+1 Relic backpack slot.,packing_prowess,false,none,Accepted Hub expansion.,approved_expansion
sack_extension,central_hub,Sack Extension,Single,+1 Relic backpack slot.,organizers_trick,false,none,Accepted Hub expansion.,approved_expansion
toolbelt,central_hub,Toolbelt,Single,+1 Tetris Equipment backpack slot.,gear_vault,false,none,Accepted Hub expansion.,approved_expansion
satchel_room,central_hub,Satchel Room,Single,+1 Tetris Equipment backpack slot.,toolbelt,false,none,Accepted Hub expansion.,approved_expansion
modular_capacity,central_hub,Modular Capacity,Single,+2 backpack slots usable by either Relics or Tetris Equipment.,sack_extension;satchel_room,false,none,Shared flexible backpack capacity requires inventory implementation.,approved_expansion
portable_storage,central_hub,Portable Storage,Single,+1 Relic and +1 Tetris Equipment backpack slot.,sack_extension;satchel_room,false,none,Accepted Hub expansion.,approved_expansion
steady_heart,central_hub,Steady Heart,Single,Take 20% less damage for 5 seconds after being revived.,second_wind,false,none,Timed post-revival buff.,approved_expansion
revival_momentum,central_hub,Revival Momentum,Single,"After being revived, deal +10% damage for 5 seconds.",steady_heart,false,none,Timed post-revival buff.,approved_expansion
tenacity,central_hub,Tenacity,Single,"Below 25% HP, take 10% less damage.",revival_momentum,false,none,HP-threshold defensive effect.,approved_expansion
wounded_fury,central_hub,Wounded Fury,Single,"Below 25% HP, deal +10% damage.",tenacity,false,none,HP-threshold offensive effect.,approved_expansion
expedition_gear,central_hub,Expedition Gear,Single,+1 Relic backpack slot and +5% permanent-currency gain.,organizers_trick;treasure_affinity,false,none,Combines inventory and permanent-currency effects.,approved_expansion
water_affinity,central_hub,Water Affinity,Repeatable,+0.5% relative I-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
earth_affinity,central_hub,Earth Affinity,Repeatable,+0.5% relative O-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
chaos_affinity,central_hub,Chaos Affinity,Repeatable,+0.5% relative T-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
wind_affinity,central_hub,Wind Affinity,Repeatable,+0.5% relative S-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
fire_affinity,central_hub,Fire Affinity,Repeatable,+0.5% relative Z-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
electric_affinity,central_hub,Electric Affinity,Repeatable,+0.5% relative J-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
heal_affinity,central_hub,Heal Affinity,Repeatable,+0.5% relative L-piece selection weight per level; maximum level 50 and +25% relative weight.,,false,none,Standalone independent Tetromino Affinity cluster; modifies normalized random-selection weight without removing other pieces.,approved
tidal_resilience,tides,Tidal Resilience,Single,+20 Max HP.,TBD (Central Hub),false,none,Central Hub prerequisite link remains configurable/TBD.,approved_existing
tidal_ward,tides,Tidal Ward,Single,+5% damage reduction.,TBD (Central Hub),false,none,Percentage damage reduction is provisional pending the global DR stacking formula; Central Hub prerequisite link remains configurable/TBD.,approved_existing
tidal_core,tides,Tidal Core,Grand Keystone,+25 Max HP; +15% damage reduction.,tidal_resilience;tidal_ward,false,none,The +15% damage reduction component is provisional pending the global DR stacking formula.,approved_existing
S1,tides,Tidal Anchor,Single,+10 Max HP.,tidal_core,false,none,Shared trunk.,approved
fortify,tides,Fortify,Repeatable,+3% damage reduction per level; diminishing returns.,tidal_core,false,none,Only repeatable node in Tides; percentage DR and diminishing-return formula require specification.,approved_existing
S4,tides,Ebb and Flow,Single,Heal 6 HP whenever a new wave begins after Wave 1 within a multi-wave battle; capped at Max HP; no trigger at Wave 1 or battle start.,tidal_core,false,none,Wave-start recovery trigger.,approved
S2,tides,Measured Surge,Single,"Increase Shield granted by reactions by +15%; add percentage bonuses together, multiply base reaction Shield and floor, then add flat Shield bonuses; Shield expires after the next single enemy attack action.",S1,false,none,Requires reaction-Shield bonus calculation; preserve standard single-attack Shield expiration.,approved
S5,tides,Dense Stone,Single,PROVISIONAL: +4% damage reduction while current HP is at or above 50% of Max HP.,fortify,false,none,Provisional pending percentage DR implementation and stacking formula.,provisional
S6,tides,Steady Rhythm,Single,"Every 6th player Tetris piece settlement in a battle grants +6 Shield; expires after the next single enemy attack action. Count settlements across the entire battle, including consecutive waves; reset only when the battle ends.",S1,false,none,Requires a new battle-wide player settlement counter.,approved
S7,tides,Restorative Pulse,Single,"Increase healing-reaction HP restoration by +15%; add percentage bonuses together, multiply base reaction healing and floor, then add flat healing bonuses; clamp to missing HP.",S1,false,none,Requires reaction-healing bonus calculation.,approved
S8,tides,Deep Well,Single,+20 Max HP.,S4,false,none,Shared trunk.,approved
S3,tides,Forking Current,Single,+15 Max HP.,S2,false,none,Required spine node for both specialization choices.,approved
S9,tides,Brace for Impact,Single,PROVISIONAL: +6% damage reduction against an enemy attack action when the player has no active Shield.,S6,false,none,Provisional pending percentage DR implementation and stacking formula.,provisional
S10,tides,Low-Tide Mending,Single,"When a reaction heals, if HP is below 50% of Max HP according to the shared pre_reaction_hp snapshot captured before that reaction event's healing effects, add +4 flat HP after percentage bonuses and flooring; clamp to missing HP.",S7,false,none,Uses the same pre_reaction_hp snapshot as LS-15 and LS-20; process once per reaction event without recursion; requires reaction-healing calculation.,approved
S11,tides,Stonebound Core,Single,PROVISIONAL: +10 Max HP and +5% damage reduction.,S5,false,none,Max HP uses existing mechanics; percentage DR is provisional pending implementation and stacking formula.,provisional
basalt_bulwark,tides,Basalt Bulwark,Exclusive Fork,+15% damage reduction.,S3,true,basalt_bulwark,Locks Living Spring and LS-01–LS-20; refundable for 100% of purchase cost. Percentage DR is provisional pending the global formula.,approved_existing
living_spring,tides,Living Spring,Exclusive Fork,Heal 10 HP at the start of each battle.,S3,true,living_spring,Locks Basalt Bulwark and BB-01–BB-20; refundable for 100% of purchase cost.,approved_existing
BB-01,tides,Basalt Shell,Single,"+15 Max HP and +5% to Shield granted by reactions; percentage Shield bonuses are additive, floored after multiplying base Shield, then flat bonuses are added.",basalt_bulwark,false,basalt_bulwark,Requires reaction-Shield bonus calculation; Max HP uses existing mechanics.,approved
BB-02,tides,Bulwark Aegis,Single,"Whenever a reaction grants Shield, add +3 flat Shield after percentage bonuses and flooring.",basalt_bulwark,false,basalt_bulwark,Requires reaction-Shield bonus calculation.,approved
BB-03,tides,Deep Bedrock,Single,PROVISIONAL: +6% damage reduction against enemy attack actions.,basalt_bulwark,false,basalt_bulwark,Provisional pending percentage DR implementation and stacking formula.,provisional
BB-04,tides,Reinforced Rim,Single,"When an enemy attack action hits while active Shield exists, reduce incoming damage by 4 flat before Shield absorption; minimum damage 0; Shield still expires after that attack.",BB-01;BB-02,false,basalt_bulwark,New flat DR implementation in apply_enemy_attack_action().,approved
BB-05,tides,Tectonic Brace,Single,PROVISIONAL: +5% damage reduction against enemy attack actions during Wave 2 or higher of a multi-wave battle; evaluate current wave when attack resolves.,BB-01;BB-03,false,basalt_bulwark,Provisional pending percentage DR implementation and stacking formula.,provisional
BB-06,tides,Stone Bastion,Single,+20 Max HP.,BB-04;BB-05,false,basalt_bulwark,Max HP uses existing mechanics.,approved
BB-07,tides,Crisp Ward,Single,"Increase Shield granted by reactions by +10%; additive with other percentage reaction-Shield bonuses before flooring, then flat bonuses.",BB-04,false,basalt_bulwark,Requires reaction-Shield bonus calculation.,approved
BB-08,tides,Quarry Temper,Single,"After an enemy attack action resolves with Shield depleted or absent, grant +5 Shield for the next enemy attack action only.",BB-05,false,basalt_bulwark,Requires attack-resolution flow integration; new Shield is granted after the prior attack and its Shield expiration complete.,approved
BB-09,tides,Crystalline Guard,Single,"When a reaction grants Shield while Shield is already active, add +5 flat Shield once per reaction event.",BB-06;BB-07,false,basalt_bulwark,Requires additive Shield stacking in apply_shield() once per reaction event.,approved
BB-10,tides,Monolith Stance,Single,PROVISIONAL: +7% damage reduction when current HP is below 50% of Max HP.,BB-06;BB-08,false,basalt_bulwark,Provisional pending percentage DR implementation and stacking formula.,provisional
BB-11,tides,Granite Plating,Single,+25 Max HP.,BB-10,false,basalt_bulwark,Max HP uses existing mechanics.,approved
BB-12,tides,Unshielded Bastion,Single,"When an enemy attack action hits with no active Shield, reduce incoming damage by 5 flat immediately before HP damage; minimum damage 0.",BB-11,false,basalt_bulwark,New unshielded flat DR in apply_enemy_attack_action(); independent of percentage DR.,approved
BB-13,tides,Deep-Core Anchor,Single,PROVISIONAL: +8% damage reduction against enemy attack actions while current HP is at or above 70% of Max HP; evaluate immediately before attack resolves.,BB-12,false,basalt_bulwark,Provisional pending percentage DR implementation and stacking formula.,provisional
BB-14,tides,Tempered Reaction,Single,"Increase Shield granted by reactions by an additional +10%; additive with other percentage reaction-Shield bonuses before flooring, then flat bonuses.",BB-09,false,basalt_bulwark,Requires reaction-Shield bonus calculation.,approved
BB-15,tides,First-Wave Carapace,Single,"At the start of Wave 1 of a battle, grant +10 Shield for the first enemy attack action only.",BB-14,false,basalt_bulwark,Requires battle/wave-start Shield trigger integration.,approved
BB-16,tides,Faultline Guard,Single,"Bonus requires S6 (Steady Rhythm), but S6 is not a hard prerequisite: whenever S6 grants +6 Shield on the 6th player piece settlement, increase the total grant to +10 Shield.",BB-15,false,basalt_bulwark,Requires S6 battle-wide settlement counter; enhancement is inactive until S6 is purchased.,approved
BB-17,tides,Obsidian Frame,Single,"+15 Max HP and reduce incoming damage from every enemy attack action by 3 flat, regardless of Shield; minimum damage 0.",BB-13,false,basalt_bulwark,New unconditional flat DR in apply_enemy_attack_action(); independent of percentage DR; Max HP uses existing mechanics.,approved
BB-18,tides,Aegis Overflow,Single,"When an enemy attack hits active Shield, capture remaining Shield after combined attack damage and pre-absorption flat DR, immediately before Shield expires; heal floor(remaining Shield / 2), capped at missing HP.",BB-16,false,basalt_bulwark,Requires post-absorption remaining-Shield-to-heal integration before Shield expiration.,approved
BB-19,tides,Mantle of Basalt,Single,PROVISIONAL: +20 Max HP and +5% damage reduction against enemy attack actions; requires both internal lanes.,BB-17;BB-18,false,basalt_bulwark,Max HP uses existing mechanics; percentage DR provisional.,provisional
BB-20,tides,Capstone: Sovereign Bulwark,Single,"At each new wave after Wave 1, grant +12 Shield for the first enemy attack action of that wave. While Shield is active, enemy attack actions deal 4 less flat damage before Shield absorption; stacks with BB-04 and BB-17; minimum damage 0.",BB-19,false,basalt_bulwark,Requires wave-start Shield trigger and flat DR integration. BALANCE WARNING: combined flat DR can reach 11 (BB-04 + BB-17 + BB-20); test against low-damage attacks and BB-18.,approved
LS-01,tides,Spring Basin,Single,+15 Max HP.,living_spring,false,living_spring,Existing mechanics.,approved
LS-02,tides,Verdant Trickle,Single,"Whenever a reaction triggers a heal, add +2 flat HP after percentage bonuses and flooring; clamp to missing HP.",living_spring,false,living_spring,Requires reaction-healing bonus calculation.,approved
LS-03,tides,Morning Dew,Single,Increase the Living Spring battle-start heal by +6 HP (16 HP total including the original 10); clamp to missing HP.,living_spring,false,living_spring,Existing battle-start heal mechanic.,approved
LS-04,tides,Flowing Channel,Single,"Increase healing-reaction HP restoration by +10%; additive with other percentage healing bonuses before flooring, then flat bonuses; clamp to missing HP.",LS-01;LS-02,false,living_spring,Requires reaction-healing bonus calculation.,approved
LS-05,tides,Deep Aqueduct,Single,"At each new wave after Wave 1, heal +4 HP; stacks with S4; no Wave 1/battle-start trigger; clamp to missing HP.",LS-01;LS-03,false,living_spring,Existing wave-transition trigger.,approved
LS-06,tides,Living Reservoir,Single,+25 Max HP.,LS-04;LS-05,false,living_spring,Existing Max HP mechanic.,approved
LS-07,tides,Renewing Current,Single,"At a new wave after Wave 1, if pre_wave_hp is below 60% Max HP, heal +6 HP; clamp aggregate wave-start healing to missing HP from pre_wave_hp.",LS-04,false,living_spring,Requires shared wave-start HP snapshot integration.,approved
LS-08,tides,Tidal Reprieve,Single,"After an enemy attack action, if final HP damage lost is greater than 0 and current HP remains above 0, heal +3 HP; cannot prevent defeat; clamp to missing HP.",LS-05,false,living_spring,Requires attack-resolution flow integration inside apply_enemy_attack_action().,approved
LS-09,tides,Clearwater Pulse,Single,"When a reaction grants Shield while current HP is below Max HP, also heal +3 HP once per reaction event; clamp to missing HP; no recursive triggers.",LS-06;LS-07,false,living_spring,Requires single-pass non-recursive reaction event integration.,approved
LS-10,tides,Stillwater Poise,Single,PROVISIONAL: +6% damage reduction against enemy attack actions while current HP is below 40% Max HP; evaluate immediately before attack resolves.,LS-06;LS-08,false,living_spring,Provisional pending percentage DR implementation and stacking formula.,provisional
LS-11,tides,Lush Surge,Single,"Increase healing-reaction HP restoration by +15%; additive with other percentage bonuses before flooring, then flat bonuses; clamp to missing HP.",LS-09,false,living_spring,Requires reaction-healing bonus calculation.,approved
LS-12,tides,Steadfast Wellspring,Single,"Bonus requires S6 (Steady Rhythm), but S6 is not a hard prerequisite: whenever S6 grants +6 Shield on the 6th player piece settlement, also heal +5 HP; clamp to missing HP.",LS-11,false,living_spring,Requires S6 battle-wide settlement counter; enhancement inactive until S6 is purchased.,approved
LS-13,tides,Overflowing Grace,Single,"For a healing reaction, calculate calculated_reaction_heal_before_MaxHP_clamp after all applicable percentage and flat healing bonuses; overheal = max(0, calculated_reaction_heal_before_MaxHP_clamp - missing_HP); converted_shield = min(12, floor(overheal / 2)).",LS-12,false,living_spring,"Requires overheal-to-Shield conversion; if LS-20 also grants Shield in the same reaction event, combine both amounts into one apply_shield() call. Standard single-attack expiration; no recursion.",approved
LS-14,tides,Deep-Rooted Vitality,Single,+25 Max HP.,LS-10,false,living_spring,Existing Max HP mechanic.,approved
LS-15,tides,Urgent Spring,Single,"When a reaction heals, if pre_reaction_hp is below 35% Max HP, add +6 flat HP after percentage bonuses and flooring; clamp to missing HP; single-pass, non-recursive.",LS-14,false,living_spring,Requires reaction-healing calculation and shared pre_reaction_hp snapshot.,approved
LS-16,tides,Resilient Current,Single,"At a new wave after Wave 1, if shared pre_wave_hp is below 50% Max HP, heal +8 HP; evaluate eligibility before any wave-start healing and clamp aggregate healing to missing HP from pre_wave_hp.",LS-15,false,living_spring,Requires shared wave-start HP snapshot integration.,approved
LS-17,tides,Bountiful Cascade,Single,"Whenever a reaction triggers a heal, add +4 flat HP after percentage bonuses and flooring; clamp to missing HP; required for capstone path.",LS-13,false,living_spring,Requires reaction-healing bonus calculation.,approved
LS-18,tides,Enduring Basin,Single,+20 Max HP and increase Living Spring battle-start heal by +8 HP (24 HP total including original 10 and LS-03); clamp to missing HP.,LS-16,false,living_spring,Existing Max HP and battle-start heal mechanics.,approved
LS-19,tides,Heart of the Spring,Single,"+20 Max HP and +10% healing-reaction restoration; additive with other percentage healing bonuses before flooring, then flat bonuses; clamp to missing HP; requires both lanes.",LS-17;LS-18,false,living_spring,Requires reaction-healing bonus calculation; Max HP uses existing mechanics.,approved
LS-20,tides,Capstone: Eternal Spring,Single,"At each new wave after Wave 1, heal +10 HP using shared pre_wave_hp snapshot and aggregate wave-start clamp. Whenever a reaction event heals while pre_reaction_hp is below 50% Max HP, also grant +6 Shield once per event; expires after next single enemy attack. If LS-13 also grants Shield, combine both amounts into one apply_shield() call.",LS-19,false,living_spring,Requires shared wave-start snapshot and single-pass non-recursive reaction event integration; secondary heals/Shield do not recursively trigger node effects.,approved
swift_flow,tempest,Swift Flow,Single,-5% base falling speed.,,false,none,"Approved existing node; external Central Hub prerequisite unresolved. Falling-speed formula and clamping require verification.",approved_existing
quick_hands,tempest,Quick Hands,Single,Line clears resolve 8% faster.,,false,none,"Approved existing node; external Central Hub prerequisite unresolved. Line-clear timing formula requires verification.",approved_existing
storm_heart,tempest,Storm Heart,Grand Keystone,"-15% base falling speed and +10% line-clear damage.",swift_flow;quick_hands,false,none,"Approved Keystone; requires both prerequisites. Modifier math and line-clear integration require implementation.",approved_existing
TM-01,tempest,Slipstream Cadence,Single,"When a piece settles without triggering a reaction, apply -4% falling speed for the immediately following piece settlement only; consume after that settlement; does not persist across waves.",storm_heart,false,none,"Shared spine; non-recursive one-settlement modifier. Speed formula requires verification.",proposed
gale,tempest,Gale,Repeatable,"-3% falling speed per level, with diminishing returns.",storm_heart,false,none,"Optional shared node. Diminishing-return formula and repeatable costs TBD.",approved_existing
TM-02,tempest,Static Spark,Single,"When a piece settlement triggers a reaction, deal +4 bonus damage to the leftmost surviving enemy once per reaction event.",storm_heart,false,none,"Optional shared node; separate non-recursive bonus damage event.",proposed
TM-03,tempest,Gusting Tempo,Single,"Line clears resolve an additional 6% faster; combines additively with Quick Hands for 14% faster resolution before floor/clamp.",TM-01,false,none,"Shared spine. Base duration and floor/clamp require verification.",proposed
TM-04,tempest,Draft Anchor,Single,"Every 5th player piece settlement in a battle grants one Slow/Skip suppression token to the leftmost living enemy; bosses immune.",gale,false,none,"Optional; uses battle-wide player settlement counter shared with Tides S6 and CC-10.",proposed
TM-05,tempest,Arcing Conduit,Single,"If a specific reaction includes Wind (S) or Electric (J) among its participating pieces, add 6 percentage points to attack bonus A for that reaction only.",TM-02,false,none,"Optional; inspect only participating pieces in that reaction; no recursion.",proposed
TM-06,tempest,Tailwind Drift,Single,"At each new wave after Wave 1, reduce falling speed by 6% for that wave; resets at wave transition.",TM-03,false,none,"Optional; wave-transition modifier. Speed stacking requires verification.",proposed
TM-07,tempest,Gale Surge,Single,"After a settlement clears one or more lines, grant +5% line-clear damage for the immediately following player piece settlement only; consume at the end of that settlement whether or not it clears lines.",gale,false,none,"Optional; one-settlement, non-stacking/refreshing buff; non-recursive.",proposed
TM-08,tempest,Static Ward,Single,"When a reaction applies Slow or Skip, gain +4 flat Shield for the next single enemy attack action; once per reaction event.",TM-05,false,none,"Optional; flat Shield grant, not a percentage. Standard single-attack expiry.",proposed
TM-09,tempest,Eye of the Gale,Single,+10% line-clear damage.,TM-06,false,none,"Shared spine endpoint and specialization gateway.",proposed
TM-10,tempest,Breaker's Rhythm,Single,"When an enemy counter reaches zero and its attack action triggers, reduce that attack's damage by 4 flat; bosses included; once per attack action.",TM-07,false,none,"Optional; ordering against other flat/percentage DR and Shield absorption requires combat specification.",proposed
TM-11,tempest,Tempest Core,Single,"Line clears resolve 5% faster and grant +5% line-clear damage.",TM-08,false,none,"Optional deep shared trunk node.",proposed
storm_surge,tempest,Storm Surge,Exclusive Fork,"Line clears grant +5% damage per stack for 10 seconds; stacks apply to both reaction damage and line-clear damage; unlimited stacks.",TM-09,true,storm_surge,"Locks Chrono Coil and CC-01–CC-20; 100% refundable with dependent path. One base stack per line-clearing settlement; independent 10-second gameplay timers pause during pause/suspension; persist across waves; clear at battle end.",approved_existing
chrono_coil,tempest,Chrono Coil,Exclusive Fork,"-20% falling speed while no living enemy in the active wave has an unpaused counter greater than zero.",TM-09,true,chrono_coil,"Locks Storm Surge and SS-01–SS-20; 100% refundable with dependent path. Defeated enemies excluded; Disabled/paused counters excluded; counter zero resolves immediately.",approved_existing
SS-01,tempest,Crest Momentum,Single,"Increases Storm Surge bonus to +7% per active stack for both reaction and line-clear damage.",storm_surge,false,storm_surge,"Tier 1; does not alter stack duration or timer rules.",proposed
SS-02,tempest,Snap Clear,Single,Line clears resolve 10% faster.,storm_surge,false,storm_surge,Tier 1 line-clear speed.,proposed
SS-03,tempest,Sparked Edge,Single,+10% line-clear damage.,storm_surge,false,storm_surge,Tier 1 line-clear damage.,proposed
SS-04,tempest,Chain Gust,Single,"A settlement that triggers a reaction and clears at least one line grants one extra Storm Surge stack; once per settlement.",SS-01,false,storm_surge,"Tier 1 merge; extra stack has independent 10-second timer.",proposed
SS-05,tempest,Overload Current,Single,"A settlement clearing at least 2 lines deals +8 bonus damage to all living enemies once per settlement.",SS-02;SS-03,false,storm_surge,"Tier 1 merge; separate non-recursive AoE bonus damage.",proposed
SS-06,tempest,Tempest Vanguard,Single,"At each new wave after Wave 1, grant one Storm Surge stack with an independent 10-second timer.",SS-04;SS-05,false,storm_surge,"Tier 2; no Wave 1 trigger; obeys unlimited-stack and timer rules.",proposed
SS-07,tempest,Flash Step,Single,"Line clears resolve 8% faster; if the previous piece settlement cleared lines, reduce falling speed by 5% for the current settlement.",SS-04,false,storm_surge,"Tier 2; speed modifier formula requires verification.",proposed
SS-08,tempest,Raging Squall,Single,"While at least 3 Storm Surge stacks are active, add 10 percentage points to reaction attack bonus A.",SS-05,false,storm_surge,"Tier 2; evaluate active stacks when reaction resolves.",proposed
SS-09,tempest,Volt Conduction,Single,"When a reaction deals damage while at least one Storm Surge stack is active, deal +5 bonus damage to its target(s) once per reaction event.",SS-06;SS-07,false,storm_surge,"Tier 2; separate non-recursive bonus damage.",proposed
SS-10,tempest,Twin Gale,Single,"Consecutive line-clearing settlements grant one bonus Storm Surge stack on the second and subsequent consecutive settlements; reset streak on a non-clear settlement or battle end.",SS-06;SS-08,false,storm_surge,"Tier 2; dedicated battle-wide consecutive-clear streak counter.",proposed
SS-11,tempest,Gale-Force Cleave,Single,+15% line-clear damage.,SS-09,false,storm_surge,"Tier 3 Lane A 1/3; direct line-clear damage boost.",proposed
SS-12,tempest,Surge Capacitor,Single,"TBD — replacement effect pending completion and review of the full node set. The former +2 maximum-stack-cap effect is obsolete and must not be implemented.",SS-11,false,storm_surge,"Tier 3 Lane A 2/3. Retain node identity, position and prerequisite; no stack cap exists.",provisional
SS-13,tempest,Lightning Strike,Single,"Every 4th line-clear settlement in a battle deals +15 bonus damage to the leftmost living enemy.",SS-12,false,storm_surge,"Tier 3 Lane A 3/3; shared battle-wide line-clear settlement counter with CC-13.",proposed
SS-14,tempest,Storm Conduit,Single,"When a reaction and line clear occur in the same settlement, gain +6 flat Shield once per settlement.",SS-10,false,storm_surge,"Tier 3 Lane B 1/3; flat Shield; standard single-attack expiry.",proposed
SS-15,tempest,Arc Flash,Single,"Wind (S) and Electric (J) piece reactions gain +12% reaction damage through attack bonus A.",SS-14,false,storm_surge,"Tier 3 Lane B 2/3; checks participating pieces.",proposed
SS-16,tempest,Overcharge Loop,Single,"When a reaction applies Burn, set each of its two tick values to floor(base Burn tick damage * 1.15), calculated once on application; preserve existing Burn timing and refresh rules.",SS-15,false,storm_surge,"Tier 3 Lane B 3/3; no recursion.",proposed
SS-17,tempest,Thunderous Wake,Single,+12% line-clear damage and line clears resolve 6% faster.,SS-13,false,storm_surge,Tier 4 Lane A completion.,proposed
SS-18,tempest,Maelstrom Core,Single,"When a reaction triggers while Storm Surge stacks are active, grant one additional stack once per reaction event.",SS-16,false,storm_surge,Tier 4 Lane B completion.,proposed
SS-19,tempest,Eye of the Storm,Single,+15% line-clear damage and +10% reaction damage bonus.,SS-17;SS-18,false,storm_surge,Requires both Tier 3 lanes completed.,proposed
SS-20,tempest,Capstone: Supercell Ascendant,Single,"At each new wave after Wave 1, grant 2 Storm Surge stacks and deal +12 bonus damage to all living enemies; while stacks are active, line clears resolve 10% faster.",SS-19,false,storm_surge,"Capstone; wave trigger occurs after prior settlement fully resolves; stacks obey unlimited independent timers.",proposed
CC-01,tempest,Pendulum Hold,Single,"While Chrono Coil's no-active-counter condition is true, reduce falling speed by an additional 10%.",chrono_coil,false,chrono_coil,Tier 1; speed formula requires verification.,proposed
CC-02,tempest,Temporal Drag,Single,"When a settlement applies Slow or Skip, reduce falling speed by 5% for the next piece settlement only.",chrono_coil,false,chrono_coil,Tier 1; one-settlement speed modifier.,proposed
CC-03,tempest,Calm Before the Squall,Single,"At Wave 1 start, apply one Slow/Skip suppression token to the leftmost living enemy; bosses immune.",chrono_coil,false,chrono_coil,Tier 1; battle-start trigger.,proposed
CC-04,tempest,Stillness Ward,Single,"The first time the no-active-counter condition becomes true in a battle, grant +6 flat Shield if no Shield is active; trigger is consumed even if Shield is already active.",CC-01;CC-02,false,chrono_coil,"Tier 1 merge; once per battle; standard single-attack expiry.",proposed
CC-05,tempest,Clockwork Precision,Single,"Line clears resolve 10% faster while at least one living enemy has a pending suppression token or a Disabled/paused counter.",CC-01;CC-03,false,chrono_coil,"Tier 1 merge; evaluate live enemy counter/status state.",proposed
CC-06,tempest,Wavebreaker Dial,Single,"At each new wave after Wave 1, apply one Slow/Skip suppression token to the leftmost living non-boss enemy.",CC-04;CC-05,false,chrono_coil,"Tier 2; once per wave transition.",proposed
CC-07,tempest,Quiet Interval,Single,"After an enemy's Disable expires, reduce that enemy's next attack action damage by 4 flat; applies once; a new Disable expiration before consumption refreshes the pending effect; bosses cannot trigger it.",CC-04,false,chrono_coil,"Tier 2; per-enemy pending effect; clear on enemy removal or battle end; attack-order integration required.",proposed
CC-08,tempest,Measured Tempo,Single,"Reduce falling speed by 8% while at least one living enemy in the active wave has an active counter equal to 1; bosses included; Disabled/paused counters and defeated enemies excluded.",CC-05,false,chrono_coil,"Tier 2; bosses included in ordinary counter checks.",proposed
CC-09,tempest,Stalled Tide,Single,"When a reaction applies Slow or Skip, deal +6 bonus damage to that target if its counter is 2 or less; once per reaction event.",CC-06;CC-07,false,chrono_coil,"Tier 2; separate non-recursive bonus damage.",proposed
CC-10,tempest,Phase Lock,Single,"Every 7th player piece settlement in a battle grants +8 flat Shield for the next single enemy attack action.",CC-06;CC-08,false,chrono_coil,"Tier 2; shares battle-wide player settlement counter with Tides S6 and TM-04.",proposed
CC-11,tempest,Chrono Drift,Single,"Reduce falling speed by 10% while the Chrono Coil no-active-counter condition is true.",CC-09,false,chrono_coil,"Tier 3 Lane A 1/3; speed formula requires verification.",proposed
CC-12,tempest,Featherfall Frame,Single,"Line clears resolve 8% faster and gain +10% line-clear damage.",CC-11,false,chrono_coil,Tier 3 Lane A 2/3.,proposed
CC-13,tempest,Time-Dilation Pulse,Single,"Every 5th line-clear settlement in a battle applies one Slow/Skip suppression token to all living non-boss enemies.",CC-12,false,chrono_coil,"Tier 3 Lane A 3/3; shared battle-wide line-clear settlement counter with SS-13.",proposed
CC-14,tempest,Counter-Siphon,Single,"When Slow or Skip suppresses an enemy's counter decrement, record a per-enemy marker; when that enemy's next attack action resolves, grant +8 flat Shield for the next single enemy attack action.",CC-10,false,chrono_coil,"Tier 3 Lane B 1/3; marker refreshes without stacking; clear on enemy death/removal, wave transition or battle end; Disable pauses decrements so none are suppressed while paused.",proposed
CC-15,tempest,Suppressive Arc,Single,"Reactions that apply Slow or Skip gain +10% reaction damage through attack bonus A.",CC-14,false,chrono_coil,Tier 3 Lane B 2/3.,proposed
CC-16,tempest,Null-Cycle Anchor,Single,"When a reaction hits a living enemy whose counter is Disabled/paused, deal +8 bonus damage to that enemy once per reaction event.",CC-15,false,chrono_coil,"Tier 3 Lane B 3/3; separate non-recursive bonus damage.",proposed
CC-17,tempest,Epoch Governor,Single,"Reduce falling speed by 8% and grant +12% line-clear damage.",CC-13,false,chrono_coil,Tier 4 Lane A completion.,proposed
CC-18,tempest,Apex Chronometer,Single,"Immediately before Wave 2+ enemies are initialized, grant +8 flat Shield for the next single enemy attack action.",CC-16,false,chrono_coil,"Tier 4 Lane B completion; pre-wave initialization hook.",proposed
CC-19,tempest,Heart of the Coil,Single,"+15% line-clear damage and reduce falling speed by 8% while the no-active-counter condition is true.",CC-17;CC-18,false,chrono_coil,Requires both Tier 3 lanes completed.,proposed
CC-20,tempest,Capstone: Sovereign Chronos,Single,"At each new wave after Wave 1, apply one Slow/Skip suppression token to all living non-boss enemies and grant +10 flat Shield for the next single enemy attack; while the no-active-counter condition is true, line clears resolve 12% faster.",CC-19,false,chrono_coil,Capstone; wave transition and Shield expiry use shared rules.,proposed
ember_grasp,ember,Ember Grasp,Single,+10% reaction damage.,TBD (Central Hub),false,none,Approved original Ember prerequisite; external Hub connection remains unresolved.,approved_existing
firelight,ember,Firelight,Single,+10% reaction damage and +5% critical-hit chance.,ember_grasp,false,none,Approved original Ember prerequisite; critical-hit system remains provisional.,approved_existing
conflagration,ember,Conflagration,Single,+10% line-clear damage.,firelight,false,none,Approved original Ember prerequisite.,approved_existing
ember_soul,ember,Ember Soul,Grand Keystone,+30% reaction damage and +20% line-clear damage.,conflagration,false,none,Approved original Ember Grand Keystone.,approved_existing
inferno,ember,Inferno,Repeatable,"Level L grants 6% * (0.90^(L - 1)) percentage points to reaction attack_bonus_percent; level 1 is 6%, level 2 is 5.4%, level 3 is 4.86%.",ember_soul,false,none,Exact diminishing-return formula approved; purchase costs remain TBD.,approved_existing
EM-01,ember,Kindled Spine,Single,+8% reaction damage.,ember_soul,false,none,Shared post-Keystone node.,approved
EM-02,ember,Pyroclastic Ash,Single,"When a settlement triggers at least one reaction, deal +4 bonus damage to the leftmost surviving enemy once per settlement.",ember_soul,false,none,Separate non-recursive bonus-damage event.,approved
EM-03,ember,Chaos Spark,Single,Reactions involving at least one Chaos or Fire participant gain +8% reaction damage.,EM-01,false,none,Element-qualified reaction attack bonus.,approved
EM-04,ember,Cinder Step,Single,"When a settlement clears at least one line and triggers no reaction, grant +8% line-clear damage to the next settlement only; consume at that settlement's end regardless of whether it clears a line.",EM-01,false,none,Single-settlement buff; refreshes rather than stacks.,approved
EM-05,ember,Scorched Rhythm,Single,Every fourth line-clear settlement in a battle deals +10 bonus AoE damage to all living enemies.,inferno,false,none,Battle-wide line-clear settlement counter; non-recursive bonus damage.,approved
EM-06,ember,Blazing Chain,Single,"When a settlement resolves two or more reactions, each reaction after the first gains +10% reaction damage.",EM-03,false,none,Evaluated per reaction during the same settlement; preserve reaction order.,approved
EM-07,ember,Volcanic Core,Single,+12% line-clear damage.,EM-02,false,none,Shared post-Keystone node.,approved
EM-08,ember,Combustion Pulse,Single,"When a reaction applies Burn, deal +5 bonus damage to the burned target.",EM-04,false,none,Separate non-recursive bonus damage after status application.,approved
EM-09,ember,Ashen Ward,Single,"When a settlement triggers a reaction and clears at least one line, grant +5 flat Shield once for that settlement; Shield expires after the next single enemy attack action.",EM-05,false,none,Flat Shield grant; standard single-attack expiration.,approved
EM-10,ember,Flare Conduit,Single,+10% reaction damage and +10% line-clear damage.,EM-06,false,none,Shared damage modifiers.,approved
EM-11,ember,Ember Resonance,Single,"While the player has an active timed buff or Shield, gain +8% line-clear damage.",EM-07,false,none,Condition checked for the line-clear damage event.,provisional
EM-12,ember,Rift Ignition,Single,"When a reaction hits an enemy already affected by Burn, Slow, Skip or Attack Weaken, deal +6 bonus damage to that enemy.",EM-08,false,none,Separate non-recursive bonus damage; evaluate existing status at reaction hit.,approved
EM-13,ember,Smoldering Surge,Single,"When a settlement clears at least three lines, gain +12% reaction damage for 8 gameplay-time seconds; pause while paused or suspended, refresh this source's timer on retrigger, and clear at battle end.",EM-09,false,none,Independent source timer; stacks additively with other active reaction damage modifiers.,approved
EM-14,ember,Crucible Edge,Single,+12% line-clear damage.,EM-10,false,none,Shared post-Keystone node.,approved
EM-15,ember,Pyre Catalyst,Single,"When a single-target reaction deals damage, deal +6 bonus damage to the leftmost living enemy after the reaction damage and formation compaction.",EM-11,false,none,Separate non-recursive bonus damage; target selected after compaction.,approved
EM-16,ember,Obsidian Ember,Single,+8% reaction damage and +5% critical-hit chance.,EM-12,false,none,Critical-hit system remains provisional.,provisional
EM-17,ember,Thermal Gate,Single,+10% reaction damage and +10% line-clear damage.,EM-14,false,none,Mandatory shared-spine node before either specialization fork.,approved
inferno_focus,ember,Inferno Focus,Exclusive Fork,+25% reaction damage; locks Spark Discipline and its dependent path.,EM-17,true,inferno_focus,Refundable specialization choice; opposite specialization is locked.,approved_existing
spark_discipline,ember,Spark Discipline,Exclusive Fork,+15% critical-hit chance; locks Inferno Focus and its dependent path.,EM-17,true,spark_discipline,Refundable specialization choice; opposite specialization is locked; critical-hit system remains provisional.,approved_existing
IF-01,ember,Hellfire Mantle,Single,+15% reaction damage; each reaction grants 1 Heat charge up to 5; Heat resets at battle end.,inferno_focus,false,inferno_focus,Battle-scoped Heat tracker; generation occurs per reaction event.,approved
IF-02,ember,Wildfire Surge,Single,"Spending or consuming Heat grants +12% reaction damage for 6 gameplay-time seconds; pause while paused or suspended, refresh this source timer on retrigger, and clear at battle end.",IF-01,false,inferno_focus,Independent source timer; additive with other active reaction damage modifiers.,approved
IF-03,ember,Chaos Detonation,Single,AoE reactions gain +12% reaction damage.,IF-01,false,inferno_focus,AoE reaction modifier.,approved
IF-04,ember,Thermal Overload,Single,"At 5 Heat, the next reaction consumes all 5 Heat and deals +20 bonus AoE damage once per battle.",IF-02,false,inferno_focus,Once-per-battle trigger; separate non-recursive bonus damage.,approved
IF-05,ember,Chaotic Flux,Single,Reactions with at least two distinct participating elements gain +10% reaction damage.,IF-03,false,inferno_focus,Checks distinct participating elements in that reaction event.,approved
IF-06,ember,Furnace Core,Single,+15% reaction damage and +10% line-clear damage.,IF-04;IF-05,false,inferno_focus,Requires both Tier 1 specialization lanes.,approved
IF-07,ember,Scorching Gale,Single,Reactions using a Wind (S) piece gain +12% reaction damage and apply a separate 10% next-attack damage reduction to hit enemies for their next single enemy attack action; multiply sequentially with Attack Weaken's 25% reduction and floor once after combined enemy-side percentage reductions.,IF-06,false,inferno_focus,"Distinct factor 0.90; Attack Weaken factor 0.75; combined base * 0.75 * 0.90, then floor before player-side DR/Shield. Refresh without stacking; consume on that enemy's next attack; no counter suppression.",approved
IF-08,ember,Molten Slag,Single,A reaction involving Earth (O) gains +12% reaction damage and grants +6 flat Shield; Shield expires after the next single enemy attack action.,IF-07,false,inferno_focus,Flat Shield grant; standard single-attack expiration.,approved
IF-09,ember,Eruptive Maw,Single,"When a reaction defeats an enemy, deal +10 bonus damage to the leftmost surviving enemy for each enemy defeated by that reaction.",IF-08,false,inferno_focus,Resolve after reaction damage and formation compaction; non-recursive.,approved
IF-10,ember,Rift Conduit,Single,"When a piece settlement triggers a reaction, gain 1 Heat up to 5 and +8% reaction damage for 6 gameplay-time seconds; pause while paused or suspended, refresh this source timer on retrigger, and clear at battle end.",IF-06,false,inferno_focus,Heat is granted once per reaction-triggering settlement; independent source timer stacks additively with other reaction damage modifiers.,approved
IF-11,ember,Abyssal Spark,Single,Reactions with catalogue multiplier M >= 1.50 gain +15% reaction damage.,IF-10,false,inferno_focus,Checks the reaction catalogue multiplier.,approved
IF-12,ember,Volatile Feedback,Single,Each Burn tick dealt to each enemy grants 1 Heat up to 5.,IF-11,false,inferno_focus,Heat gain is per enemy Burn tick; battle-scoped cap 5.,approved
IF-13,ember,Blaze Tempo,Single,"Gain +4% line-clear damage per active Heat charge, up to +20%.",IF-07,false,inferno_focus,Uses current Heat count; Heat cap is 5.,approved
IF-14,ember,Entropy Syphon,Single,"When a reaction applies Burn, Slow, Skip or Attack Weaken, deal +7 bonus damage once to each surviving enemy that received a status in that reaction event.",IF-10,false,inferno_focus,"After reaction damage, status application and formation compaction; once per qualifying surviving target; no recursion.",approved
IF-15,ember,Infernal Cascade,Single,"At the start of each new wave after Wave 1, gain 2 Heat up to 5 and +15% reaction damage for 8 gameplay-time seconds; pause while paused or suspended, refresh this source timer on retrigger, and clear at battle end.",IF-09;IF-13,false,inferno_focus,Triggers after prior settlement boundary and before new-wave enemy initialization; independent timer stacks additively.,approved
IF-16,ember,Cataclysmic Coil,Single,"When a settlement clears at least two lines while holding at least 3 Heat, deal +14 bonus AoE damage.",IF-12;IF-14,false,inferno_focus,Checks Heat at the defined settlement event; separate non-recursive bonus damage; does not consume Heat.,approved
IF-17,ember,Searing Dominion,Single,+18% reaction damage and +10% line-clear damage.,IF-09,false,inferno_focus,Specialization branch node.,approved
IF-18,ember,Void Singularity,Single,+18% reaction damage; each reaction on a newly settled piece deals +8 bonus damage to the leftmost surviving enemy.,IF-12,false,inferno_focus,Bonus damage once per reaction event; target selected after formation compaction; non-recursive.,approved
IF-19,ember,Heart of the Inferno,Single,+20% reaction damage and +15% line-clear damage.,IF-17;IF-18,false,inferno_focus,Requires both specialization sub-lanes.,approved
IF-20,ember,Capstone: Cataclysmic Inferno,Single,"+25% reaction damage; when a settlement clears at least one line and triggers a reaction, deal +18 bonus AoE damage.",IF-19,false,inferno_focus,Capstone; separate non-recursive bonus damage.,approved
SD-01,ember,Precision Edge,Single,+10% critical-hit chance and +15% critical damage.,spark_discipline,false,spark_discipline,Critical-hit system provisional; chance and damage bonuses are additive within applicable scope.,provisional
SD-02,ember,Aimed Strike,Single,+8% critical-hit chance for reaction damage events.,SD-01,false,spark_discipline,Critical-hit system provisional.,provisional
SD-03,ember,Calculated Cleave,Single,+8% critical-hit chance for line-clear damage events.,SD-01,false,spark_discipline,Critical-hit system provisional.,provisional
SD-04,ember,Deadeye Focus,Single,"A reaction critical hit grants +10% critical-hit chance for 6 gameplay-time seconds; pause while paused or suspended, refresh this source timer on retrigger, and clear at battle end.",SD-02,false,spark_discipline,Critical-hit and timed-buff systems provisional.,provisional
SD-05,ember,Razor Tempo,Single,"When a settlement clears at least two lines, grant +12% critical-hit chance to the next settlement's line-clear damage only; consume at that settlement's end regardless of whether it clears a line.",SD-03,false,spark_discipline,Single-settlement buff; critical-hit system provisional.,provisional
SD-06,ember,Disciplined Sight,Single,+10% critical-hit chance and +20% critical damage.,SD-04;SD-05,false,spark_discipline,Critical-hit system provisional; requires both sub-lanes.,provisional
SD-07,ember,Sparked Volley,Single,A reaction critical hit deals +6 bonus damage to the leftmost surviving enemy.,SD-06,false,spark_discipline,Separate non-recursive bonus damage; critical-hit system provisional.,provisional
SD-08,ember,Lethal Arc,Single,A reaction critical hit gains +25% critical damage.,SD-07,false,spark_discipline,Critical-hit system provisional.,provisional
SD-09,ember,Chain Breaker,Single,"When a reaction critically hits a non-boss enemy that already has a pending Slow or Skip suppression token, refresh that existing token without stacking; no new status or token type is created.",SD-08,false,spark_discipline,"Preserves the shared single-token, non-stacking Slow/Skip rule and full Boss immunity; critical-hit system provisional.",provisional
SD-10,ember,Severing Line,Single,A line-clear critical hit gains +25% critical damage.,SD-09,false,spark_discipline,Critical-hit system provisional.,provisional
SD-11,ember,Keen Opening,Single,The first line-clear damage event in each wave gains +20% critical-hit chance.,SD-10,false,spark_discipline,Wave-scoped trigger; critical-hit system provisional.,provisional
SD-12,ember,Shattering Edge,Single,A line-clear critical hit deals +8 bonus damage to the leftmost surviving enemy.,SD-11,false,spark_discipline,Separate non-recursive bonus damage; critical-hit system provisional.,provisional
SD-13,ember,Focused Breath,Single,A settlement with no critical hit grants +10% critical-hit chance to the next settlement; consume at that next settlement's end regardless of whether it crits.,SD-12,false,spark_discipline,Single-settlement buff; critical-hit system provisional.,provisional
SD-14,ember,Crimson Spark,Single,"When a critical hit occurs while the player has Shield, grant +5 flat Shield once per settlement; Shield expires after the next single enemy attack action.",SD-13,false,spark_discipline,Flat Shield grant; critical-hit system provisional.,provisional
SD-15,ember,Storm-Forged Eye,Single,"While a timed buff is active, critical hits gain +20% critical damage.",SD-14,false,spark_discipline,Critical-hit and timed-buff systems provisional.,provisional
SD-16,ember,Executioner's Cadence,Single,Every fifth critical hit in a battle deals +16 bonus AoE damage.,SD-15,false,spark_discipline,Battle-wide critical-hit counter; separate non-recursive bonus damage.,provisional
SD-17,ember,Grandmaster's Aim,Single,+12% critical-hit chance and +20% critical damage.,SD-16,false,spark_discipline,Critical-hit system provisional.,provisional
SD-18,ember,Sundering Strike,Single,+15% line-clear damage and +20% line-clear critical damage.,SD-17,false,spark_discipline,Critical-hit system provisional.,provisional
SD-19,ember,Heart of the Spark,Single,"+15% critical-hit chance, +25% critical damage and +15% line-clear damage.",SD-17;SD-18,false,spark_discipline,Requires both specialization sub-lanes; critical-hit system provisional.,provisional
SD-20,ember,Capstone: Sovereign Spark,Single,Critical hits gain +35% critical damage; each reaction or line-clear critical hit deals +15 bonus AoE damage.,SD-19,false,spark_discipline,Critical-hit system provisional; bonus damage is non-recursive.,provisional
```

## Unified validation snapshot

- Central Hub: 51 nodes (44 core upgrades plus 7 standalone Tetromino Affinity upgrades).
- Tides: 57 nodes.
- Tempest: 57 nodes.
- Ember: 64 nodes (3 prerequisites, 1 Grand Keystone, 18 shared post-Keystone nodes, 2 exclusive forks and 20 nodes in each specialization).
- **Total: 229 nodes across 4 documented branches.**
- One shared header and 10 columns; all 229 node IDs are unique.
- Branch order in the table: Central Hub → Tides → Tempest → Ember.
- This document records design only. It does not claim Godot implementation, gameplay integration, CI validation, or Android testing.



## Companion gameplay specification

See [meta_upgrade_gameplay_spec.md](meta_upgrade_gameplay_spec.md) for shared purchase, currency, prerequisite, specialization, refund, persistence, effect-integration, UI, validation and AI/developer handoff rules. Read both documents together; the node catalogue remains authoritative for individual node definitions.
