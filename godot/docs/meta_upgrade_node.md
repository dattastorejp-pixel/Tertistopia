# Meta Upgrade Node Catalogue

**Status:** Design reference; not implementation authorization.  
**Branch:** `feature/tertistopia-foundation`  
**Master schema:** The exact 10-column Central Hub schema is used for both Central Hub and Tides. Keep this schema for all future branches.

## Canonical CSV schema

```csv
node_id,branch,node_name,node_type,effect,prerequisite_ids,refundable,specialization_path,design_rationale,design_status
```

- `node_id`: stable unique identifier.
- `branch`: `central_hub` or `tides`.
- `node_name`, `node_type`, `effect`: approved node identity and behavior.
- `prerequisite_ids`: semicolon-separated node IDs; `TBD (Central Hub)` means the external Hub connection is intentionally unresolved.
- `refundable`: `true` only for the two refundable Tides exclusive fork choices.
- `specialization_path`: `none`, `basalt_bulwark`, or `living_spring`.
- `design_rationale`: implementation dependencies, timing/calculation rules, provisional status explanations, fork locks and balance warnings. This field preserves branch-specific detail without changing the shared schema.
- `design_status`: `approved_original`, `approved_expansion`, `approved_existing`, `approved`, or `provisional`.

All Meta Upgrade purchases use permanent currency only. Run gold is separate and must never be used for Meta Upgrade purchases. Costs remain TBD and are not invented here.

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

## Canonical node data

The following CSV is the shared-schema source of truth for the current Central Hub and Tides design. Do not silently change IDs, names, types, effects, prerequisites, refund rules, specialization paths or approved mechanics.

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
```

## Validation snapshot

- Central Hub rows: 44.
- Tides rows: 57.
- Total rows: 101.
- Expected totals: 44 Central Hub + 57 Tides = 101.
- CSV columns: 10; all rows serialized against the same header.
- This document records design only. It does not claim Godot implementation, gameplay integration, CI validation, or Android testing.


## Companion gameplay specification

See [meta_upgrade_gameplay_spec.md](meta_upgrade_gameplay_spec.md) for shared purchase, currency, prerequisite, specialization, refund, persistence, effect-integration, UI, validation and AI/developer handoff rules. Read both documents together; the node catalogue remains authoritative for individual node definitions.


## Tempest design decisions

The owner-approved Tempest Storm Surge decisions (damage applies to both reaction and line-clear damage, unlimited stacks, independent 10-second gameplay timers that pause with gameplay) and the deferred SS-12 replacement effect are recorded in [tempest_branch_decisions.md](tempest_branch_decisions.md). The complete Tempest 57-node catalogue is being finalized separately; do not treat this decision record as the full node catalogue.
