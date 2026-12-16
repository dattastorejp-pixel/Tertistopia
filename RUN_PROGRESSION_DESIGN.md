Tertistopia — Roguelike Run Progression Design

Document: docs/RUN_PROGRESSION_DESIGN.md
Status: Design commission. Not implementation.
Author: ChatGPT (spearhead) · Owner: You · Assistant: Google AI Studio
Dependencies: Handoff.md is authoritative. This document designs the run-layer systems (map, classes, relics, equipment, economy, rewards, difficulty, lifecycle). The Meta Upgrade tree ("The Weave") is referenced as an integration point and is not re-specified here.

Status key used throughout:





[C] Confirmed in Handoff.md (do not change without approval)



[P] Proposed by this document (awaiting approval)



[U] Unresolved (needs a decision)



[I] Implemented (none — nothing is implemented)



1. Purpose, Scope, and Guiding Principles

1.1 Purpose

Define a coherent, implementable single-run structure that sits on top of the confirmed core loop (play Tetris → reactions → line clears → damage enemies → survive) and connects it to permanent progression. The run must offer meaningful route choices, build-defining loot, a clear escalation curve, and a definitive endpoint.

1.2 Scope





Branching map and route choice



Class system



Relic system



Tetris Equipment system



Shops and run economy



Rewards and progression



Difficulty system



Complete run lifecycle



Balance and exploit review



Integration contracts with confirmed systems

1.3 Non-negotiable constraints (from Handoff, preserved)





10×24 board; 7 pieces with fixed elements (I=Water, O=Earth, T=Chaos, S=Wind, Z=Fire, J=Electric, L=Heal) [C]



True random pieces; classic CW-only rotation; no SRS; no Hold; 3-piece preview [C]



Touchscreen controls only: Left / Right / Rotate CW / Soft Drop / Hard Drop; no swipes [C]



Reactions ≤3 pieces, shape-aware search, gray persistence, sequential resolution, hybrid damage [C]



Line-clear multipliers: Single ×1.5, Double ×3, Triple ×5, Tetris ×10 [C]



Enemy counters: Normal 5, Elite 4, Mini-boss 4, Boss 3; independent; attacks not telegraphed (except boss super-attacks) [C]



Player HP pool; death ends run, permanent progress retained [C]



Formation left→right, shift-left on death, boss summons, boss phases 100–70 / <70 / <40 / <15 [C]



4 difficulties: Easy, Normal, Hard, Nightmare [C]



5 Relic + 5 Tetris Equipment slots; separate expandable backpacks; swap outside combat only [C]



5 rarities; duplicate combine by name/type/star; stars double numeric value; no gold cost [C]



3-choice rewards, separate pools, skip comp = ceil(avg of 3 shop prices) [C]



Node-clear buffs in Offense/Defense/Elemental/Economy (Tetris excluded); drawbacks allowed; additive stacking; reroll-all-3 for increasing gold [C]



Gold = run currency; permanent currency = meta currency; never conflated [C]



Shop: generic node → Relic OR Equipment shop; 5 unique items; refresh each entry; no revisit; unlimited purchases; both buy both categories; sell = 50% of current purchase price [C]



Permanent upgrades not sold in run shops; conventional weapons removed [C]



2. Design Principles for the Run Layer





Every node is a choice, not a railroad. Horizontal movement = trading rewards for risk; vertical movement = pacing.



Loot defines builds. Classes set the skeleton; relics + equipment + node buffs fill it out each run.



Two resource tracks stay separate. Gold (spend in-run) and permanent currency (spend in The Weave) never mix.



Escalation is gentle but guaranteed. Acts ramp enemy stats and reward quality; bosses are the gear-checks.



No soft-locks. Every board-affecting enemy/boss effect must be recoverable by normal Tetris play (line clears).



Balance is a proposal, not a promise. All numbers here are [P] and will be tuned after first playable.



3. Branching Roguelike Map

3.1 Map model [P]

The run is 3 Acts + 1 Apex corridor + 1 Final Boss. Each Act is a 9-floor × 3-column grid generated per run. The player moves downward from the entrance (floor 0) to the Act Boss (floor 8), choosing one node per floor among 1–3 available connections. Acts 1–3 each end in an Act Boss; after Act 3's boss, a short Apex corridor (2–3 nodes) leads to the Final Boss.

flowchart TD
    S[Run Start] --> D[Difficulty + Class Select]
    D --> M[Generate Branching Map]
    M --> A1[Act 1: floors 0-8]
    A1 --> AB1[Act 1 Boss: The Obelisk]
    AB1 --> A2[Act 2: floors 0-8]
    A2 --> AB2[Act 2 Boss: The Stormcaller]
    AB2 --> A3[Act 3: floors 0-8]
    A3 --> AB3[Act 3 Boss: The Devourer]
    AB3 --> AP[Apex Corridor 2-3 nodes]
    AP --> FB[Final Boss: The Apex]
    FB --> V[Run Victory]

3.2 Node types [P]







Node



Purpose



Rewards



Encounter





Battle



Core combat



Gold + chance of one equipment category reward + node-clear buff



1–2 Normal enemies





Elite



Riskier, better loot



More gold + higher equipment chance + node-clear buff



1 Normal + 1 Elite





Miniboss



Mid-act gear-check



Guaranteed both categories (≥Epic), gold, permanent currency, buff



1–2 Normal + 1 Miniboss





Boss



Act end



Guaranteed both categories (≥Legendary), guaranteed gold, permanent currency, unique boss relic



Act Boss





Treasure



Pick 1 of 3



Gold / Relic / Tetris Equipment / special Treasure (see 3.4)



None





Shop



Spend gold



Random Relic OR Equipment shop (5 unique items) + healing option



None





Rest



Recover



Heal, or convert rest into gold/currency



None





Event



Choice



Varies by event (see 3.5)



Varies

All 8 node types are [P] catalogue items (Handoff §7.1 listed battle/elite/miniboss/boss/treasure/shop/event as suggestions; this finalizes the catalogue and adds Rest).

3.3 Node distribution and guarantees [P]

Weights per floor within an act (floors 1–7; floor 0 is the entrance, floor 8 is the Boss):







Node



Act 1



Act 2



Act 3





Battle



55%



45%



38%





Elite



10%



18%



25%





Miniboss



3%



8%



11%





Treasure



10%



9%



8%





Shop



8%



7%



6%





Rest



8%



7%



6%





Event



6%



6%



6%

Per-act guarantees (generation constraint): ≥3 Battles, ≥1 Shop, ≥1 Rest, ≥1 Treasure. Miniboss may only appear on floors 5–7 (replacing a Battle/Elite). No dead-end paths: every generated node must have at least one valid connection to the next floor; the generation algorithm back-tracks if a column would strand.

Connectivity rule: a node connects to 1–3 nodes on the next floor, but at least one connection must exist from every node (guaranteed path to the Boss).

3.4 Treasure node [P]

Three choices are offered, drawn from a treasure pool weighted by act:





Lump of gold



A single Relic (from relic pool)



A single Tetris Equipment item (from equipment pool)



Special Treasure (rarer, act-scaled): one-time powerful effect, e.g. "convert X into permanent currency," "immediately reroll your next node-clear buff for free," or "heal 30% and remove one drawback buff." Full special-treasure list is [U] until approved.

3.5 Events [P]

Event nodes present a choice with a cost/benefit. Catalogue (all [P], subject to approval):





The Elemental Shrine — choose to empower one element (+12% damage of that element for the run) or gain gold.



The Traveling Merchant — buy one discounted item (relic/equipment) or skip.



The Rift — gain permanent currency now, at the cost of 15% max HP for the run.



The Mimic Chest — open it for a relic/equipment/gold, or walk away (no risk); opening has a chance to spawn a surprise Elite.



The Hollow Well — heal 30% max HP, or drink twice for +perm currency but take damage.

3.6 Route-choice UX

After clearing a node, the map pans to show the next floor's connected nodes; the player taps one. Completed path highlights; unexplored branches dim but remain visible (the player can see what they skipped — consistent with the map being a decision surface). No backtracking (consistent with shops being non-revisitable [C]).

3.7 Escalation across the run





Enemy stats scale with act and difficulty (see §9).



Reward rarity improves with depth, never downgrades [C] (see §8.2).



Node pool shifts toward Elites and Minibosses in later acts (§3.3).



Falling speed does not auto-increase with map progression [C] (only difficulty and run upgrades affect it).



4. Classes and Playstyles

4.1 Baseline player attributes [P]





Base Max HP: 100



Base Attack stat (A_s in the reaction/line-clear formulas): 0.10 (+10%)



These are the anchors classes modify.

4.2 Class roster [P]

The roster extends the §27.12 [P] catalogue from Handoff; a few passives are refined for coherence. Four starting classes, two unlockable via permanent progression (The Weave / milestones).

Tetromancer — Elemental caster.





HP 95 · Starting bonus: +1 starting reaction damage relic? No — keep: starts with a starter Relic.



Passive: Reactions deal +12% damage; you take 20% less reaction-related enemy damage.



Unique (once/battle): Fusion — merge the next two placed pieces into a single reaction-eligible composite tile.



Strengths: best elemental burst; flexible reaction options. Weaknesses: low HP; weaker line clears; needs planning.



Elemental synergy: Water/Fire/Chaos triples. Playstyle: prioritize reaction setups and 3-element combos.

Architect — The board-builder / defender.





HP 120.



Passive: +10% damage reduction.



Unique (automatic): every 10th placed piece settles as a Bridge — clears 1 extra row.



Strengths: tanky; exceptional board control and line-clear throughput. Weaknesses: lower reaction output; slower to burst.



Elemental synergy: Earth (O) placements; plays toward clean lines rather than reaction combos.

Berserker — The line-clear attacker.





HP 110.



Passive: +10% line-clear damage.



Unique: Rage — clearing a Tetris grants +15% damage for 10s (stacks).



Strengths: massive burst via Tetris/line clears. Weaknesses: reaction-light; risky (Tetris needs setup while under pressure).



Elemental synergy: Fire (Z) and line-clear boosts; rewards holding for Tetris.

Weaver — The wind/electric speedster.





HP 90.



Passive: reveals the element of the next incoming piece; Wind+Electric reactions deal +10% damage.



Unique (once/battle): Weave — rearrange the order of the 3 preview pieces.



Strengths: information + reaction control. Weaknesses: low HP; low raw damage.



Elemental synergy: Wind (S) / Electric (J); planning-heavy.

Vagrant — Unlockable. The luck/wealth scoundrel.





HP 95.



Passive: +15% gold.



Unique (automatic): every 20th dropped piece becomes a Wild piece — you choose its element on settle.



Strengths: economy scaling; adaptable element. Weaknesses: fragile; no direct combat buff.



Elemental synergy: Chaos (T) + any; flexible reactions.

Oracle — Unlockable. The knowledge/utility caster.





HP 85.



Passive: +1 preview slot (4 previews); reveals enemy affinity weaknesses on first sight.



Unique (once/battle): Gaze — force the next reaction to target a specific enemy (overrides left-to-right targeting).



Strengths: targeting control; elemental knowledge. Weaknesses: lowest HP; no direct damage.



Elemental synergy: any; best at exploiting weaknesses.

4.3 Class progression





Starting classes: Tetromancer, Architect, Berserker, Weaver [C] (this was in the §27.12 proposal).



Unlockable: Vagrant, Oracle, plus future classes via permanent milestones [P].



Classes are selectable only at run start [C].



5. Relics

5.1 Categories [P]





Stat — flat/percent bumps (HP, DR, attack, crit).



Reaction — modify elemental reactions (damage, elemental-specific, chain).



Line-clear — modify line-clear damage and Tetris effects.



Economy — +gold, +permanent currency, shop discounts.



Survival — heal, revive, shield.



Conditional — active only under a trigger (enemy disabled, low HP, no active counter, specific element).

5.2 Rarity and stackability





5 rarities [C]: Common / Uncommon / Rare / Epic / Legendary.



Duplicates auto-combine by name/type/star; stars double the numeric value [C].



Stackable effects (numbers): all stat/reaction/line-clear/economy numeric values scale with stars.



Non-stackable effects (binary): revive, once-per-battle triggers. For these, stars scale an amount instead of stacking the trigger (e.g., Phoenix Wing: revive at 40%→80% of HP). This keeps the auto-combine rule intact without letting non-stackables multiply.

5.3 Catalogue (curated, extends §27.13) [P]







Relic



Rarity



Effect (0★)



Category





Pebble Charm



Common



+5 Max HP



Stat





Rough Stone



Common



+3% damage reduction



Stat





Cinder Chip



Common



+5% reaction damage



Reaction





Copper Cog



Common



+5% line-clear damage



Line-clear





Wind Vane



Uncommon



−5% falling speed



Stat





Earth Core



Uncommon



+5% gold



Economy





Storm Shard



Uncommon



+5% crit



Stat





Tidal Shell



Uncommon



heal 3 HP per node cleared



Survival





Conditional sample



—



—



—





Cold Charm



Uncommon



While an enemy is disabled, your reactions deal +15% damage



Conditional





Blood Pendant



Rare



While below 50% HP, +20% damage



Conditional





Ember Heart



Rare



+12% reaction damage



Reaction





Gravity Anchor



Rare



−10% falling speed



Stat





Lucky Dice



Rare



+8% gold



Economy





Mirror Shield



Rare



+8% damage reduction



Stat





Prism Core



Epic



+15% crit



Stat





Living Root



Epic



heal 8 HP per node cleared



Survival





Chrono Fragment



Epic



line clears resolve 15% faster



Line-clear





Phoenix Wing



Epic



revive once/run at 40% HP



Survival (non-stackable)





Apex Engine



Legendary



+25% line-clear damage



Line-clear





Omega Core



Legendary



+30% reaction damage



Reaction





Genesis Seed



Legendary



+20% permanent-currency gain



Economy

Boss unique relics [P]: e.g., Obelisk Fragment (Legendary, +15% damage to Earth-affinity enemies, +5% gold), Stormcaller Core (Legendary, Electric reactions chain 25%), Devourer Maw (Legendary, heal 5 HP per reaction). Full boss-relic catalogue [U].

5.4 Named combinations [P]





"Burn Loop" = Ember Heart + a burn-applying reaction relic → reactions re-trigger burn.



"Sustain Tank" = Tidal Shell + Living Root + Blood Pendant → heal while low and tanky.



"Glass Cannon" = Prism Core + Cinder Chip + Blood Pendant → high risk, high crit burst.
These are illustrative; not locked.

5.5 Acquisition and inventory [P]





Acquisition: enemy drops, node rewards, treasure, shop, boss uniques, events [C] structure.



5 equipped slots; separate backpack (8 base, expandable via The Weave) [C].



Swap outside combat only; auto-combine after combat before capacity check; discard→gold [C].


6. Tetris Equipment

6.1 Design principle — distinct from Relics

Relics modify numbers (stats, reactions, line-clear, economy, survival). Tetris Equipment modifies falling-piece gameplay — how pieces behave, how the board plays, how line clears and reactions trigger. It is passive (no manual activation), but its identity is the feel of the board, not arithmetic.

6.2 Item categories [P]







Category



What it touches



Example effect





Piece



Incoming piece behavior



faster/slower fall, spawn offset, soft-drop speed, hold-forbidden bonus





Board



Board state



extra ghost line, narrower effective clear column, gravity assist





Reaction



Reaction trigger/damage



+reaction damage, reactions trigger 1 extra time





Line-clear



Line-clear damage/effects



+line-clear damage, Tetris grants bonus





Utility



Mixed



backpack slot, preview slot, revive, gold

6.3 Catalogue (curated, extends §27.14) [P]







Equipment



Category



Rarity



Effect (0★)





Weighted Piece



Piece



Common



+5% reaction damage





Sharp Edges



Line-clear



Common



+4% line-clear damage





Balanced Fulcrum



Piece



Common



−3% falling speed





Reinforced Frame



Utility



Uncommon



+5 Max HP





Spark Coil



Reaction



Uncommon



+5% crit





Fluid Motion



Piece



Uncommon



−5% falling speed





Ghost Guide



Board



Uncommon



shows the drop landing cell more clearly





Heavy Blow



Line-clear



Rare



+10% line-clear damage





Resonant Tuning



Reaction



Rare



+10% reaction damage





Gravity Lens



Piece



Rare



−8% falling speed





Landing Pad



Board



Rare



pieces lock 20% faster (fewer misdrops)





Dual Core



Reaction



Epic



+15% reaction damage





Titan Plate



Utility



Epic



+8% damage reduction





Overdrive Chip



Reaction



Epic



+12% crit





Sway Anchor



Piece



Epic



soft-drop speed +20%





Singularity Cell



Line-clear



Legendary



+20% line-clear damage





Eternal Loop



Reaction



Legendary



reactions trigger 1 extra time per battle





Infinity Sigil



Reaction



Legendary



+25% reaction damage

6.4 Upgrade path





Star upgrades via duplicate combine: stars double the numeric value of the item's buff; no new effects added by star level [C].



Board/Piece effects that are non-numeric (e.g., Ghost Guide's clearer landing) cannot be star-scaled numerically; for these, star level scales a related numeric (e.g., Ghost Guide 1★ also −2% falling speed). This preserves the rule that stars "only scale the numerical value of the existing buff."



Eternal Loop (non-stackable trigger) star-scales by extending its trigger window rather than stacking.

6.5 Slots and inventory





5 equipped slots, separate backpack (8 base, expandable) [C].



Swap outside combat only [C]; auto-combine after combat; discard/dismantle → gold [C].

6.6 Synergy with playstyles





Architect pairs with Board/Line-clear equipment (Landing Pad, Sharp Edges).



Weaver pairs with Piece speed (Fluid Motion, Sway Anchor, Gravity Lens).



Berserker pairs with Line-clear (Singularity Cell, Heavy Blow).



Tetromancer/Vagrant pair with Reaction (Dual Core, Infinity Sigil).



7. Shops and Economy

7.1 Gold acquisition [C + P]







Source



Value



Notes





Normal enemy



per-species base gold



§27.9 [P]





Elite



≈2.5× Normal average



[P]





Miniboss



≈6× Elite



[P]





Boss



guaranteed 150 + base



[P]





Node clear



small fixed gold



[P]





Gold bonuses



multiplicative, no cap



[C]

Gold does not convert to permanent currency and vice versa [C].

7.2 Gold sinks





Buff rerolls (increasing cost: 20 → 30 → 40… gold) [P]



Shop purchases (relic/equipment) [C]



Healing in shop (see 7.5) [P]



Event costs [P]

7.3 Shop generation [C]

A generic Shop node randomly becomes a Relic Shop or Tetris Equipment Shop; never both in one visit; probability constant across the map. 5 unique item names; inventory randomized each entry; no revisit; unlimited purchases while affordable and backpack space allows.

7.4 Pricing [P]

$$\text{Price} = \text{RarityBase} \times (1 + 0.5 \times \text{Star}) \times (1 + 0.15 \times \text{Depth})$$







Rarity



RarityBase





Common



40





Uncommon



90





Rare



200





Epic



450





Legendary



1000

Sell price = 50% of current purchase price [C]. Both shop types buy both categories [C].

7.5 Healing in shops [P — resolves the §22 stale question]





Both shop types may offer a heal option: spend gold to restore HP.



Healing is a separate, always-available stall (not a listed item), so it does not consume an inventory slot.



Price scales with act; flat amount (e.g., heal 40 HP). Add an upper bound: purchasable only if below max HP, so it cannot be wasted and cannot over-heal.



No HP purchase limit per visit beyond "can't buy at full HP."

7.6 Economy balance across a run [P]





Budget model: by end of Act 1 the player has ~300–400 gold to spend; Acts 2–3 raise both income and price scaling so the player must choose between rerolls, healing, and items — not buy everything.



No infinite gold: no streak bonus [C]; gold bonuses only from relics/equipment (multiplicative, capped by drop pool).



8. Rewards and Run Progression

8.1 Reward matrix [C + P]







Source



Gold



Relic



Tetris Equip



Perm currency



Buff



Other





Battle



✓



chance (random category)



chance (random category)



small



1-of-3



—





Elite



✓ (higher)



chance



chance



small



1-of-3



—





Miniboss



✓✓



guaranteed ≥Epic (1-of-3)



guaranteed ≥Epic (1-of-3)



medium



1-of-3



—





Boss



✓✓✓ (guaranteed)



guaranteed ≥Legendary



guaranteed ≥Legendary



large



—



unique boss relic





Treasure



or



or



or



rare



—



special treasure





Event



varies



varies



varies



varies



varies



varies





Milestone



—



—



—



✓



—



(run-completion bonus)





Normal/Elite: if equipment is awarded, exactly one category is randomly chosen; the player does not pick the category [C].



Rarity improves with depth, never downgraded [C].



Skip compensation = ceil(avg of the 3 offered prices), per category independently [C].

8.2 Rarity-by-depth table [P]







Depth



Common



Uncommon



Rare



Epic



Legendary





Act 1



60%



30%



10%



0%



0%





Act 2



25%



40%



25%



10%



0%





Act 3



5%



25%



40%



22%



8%

8.3 Milestones and run-completion [P]





Milestones (permanent currency) award at: first elite killed, first miniboss, each act boss, run completion, run with each class, etc. Full milestone list [U].



Run completion (Final Boss defeated) grants a large permanent-currency reward plus unlocking progress toward new classes.



9. Difficulty System

9.1 Difficulty identities [P]







Difficulty



Identity



Starting HP



Starting fall speed



Enemy scaling



Boss scaling



Reward bonus



Special rule





Easy



Casual



120



−15% (slower)



×0.8



×0.85



+10% gold



enemy counters +1 (slower attacks)





Normal



Standard



100



baseline



×1.0



×1.0



—



—





Hard



Expert



90



+10% (faster)



×1.25



×1.3



+20% gold



no disable immunity exception





Nightmare



Master



80



+20% (faster)



×1.6



×1.7



+35% gold



Elites get an extra randomized ability





All fall-speed values are [P] proposed balance values; the confirmed rule is that difficulty affects starting falling speed [C].

9.2 Enemy scaling formula [P]

$$\text{EnemyHP} = \text{BaseHP} \times \text{Diff} \times (1 + 0.15 \times \text{Act})$$

$$\text{EnemyDmg} = \text{BaseDmg} \times \text{DiffDmg} \times (1 + 0.1 \times \text{Act})$$

9.3 Difficulty rewards





Hard/Nightmare grant increased gold and permanent currency to reward risk [P].



10. Complete Run Lifecycle

flowchart TD
    A[Main Menu] --> B[Difficulty Select]
    B --> C[Class Select]
    C --> D[Generate Map - Act 1]
    D --> E[Choose Node]
    E --> F[Enter Node]
    F --> G{Combat?}
    G -- Yes --> H[Battle: Tetris + Reactions + Line Clears]
    H --> I[Enemy counters/attacks]
    I --> J{All dead?}
    J -- No --> H
    J -- Yes --> K[Clear Node]
    K --> L[Rewards + Equipment + 1-of-3 Buff]
    L --> M{More floors?}
    M -- Yes --> E
    M -- No --> N[Act Boss]
    N --> O{Defeated?}
    O -- No --> P{Player alive?}
    P -- No --> Q[Run Defeat]
    P -- Yes --> N
    O -- Yes --> R[Act complete]
    R --> S[Next Act Map]
    S --> D
    Q --> T[Retain permanent progress]
    T --> A
    N --> U{Boss reached}

10.1 What is retained vs lost [C]

Retained across runs (permanent): permanent currency, Meta Upgrade tree (The Weave) state, unlocked classes, backpack capacity expansions, settings.
Lost at run end (run-scoped): gold, relics, Tetris Equipment, node-clear buffs, map state, current HP, class, difficulty, node progress.

10.2 Transitions





Defeat: run ends immediately; permanent progress is awarded (milestones + any perm currency earned); back to Main Menu.



Victory: Final Boss defeated → victory screen → large permanent-currency reward + class-unlock progress → Main Menu.



11. Example Complete Runs

11.1 Example Run A — "The Reaction Caster" (Normal, Tetromancer)





Act 1: picks Battle → Treasure (gets Cinder Chip) → Shop (buys Ember Heart) → Miniboss (guaranteed Epic relic: Prism Core) → Act 1 Boss (Obelisk). Build: reaction-focused. Survives by reaction burst.



Act 2: picks Battle → Elite (dual core equipment) → Shop (heal + Infinity Sigil) → Boss (Stormcaller). Build now bursts with Water/Fire triples.



Act 3: picks Battle → Miniboss → Event (Elemental Shrine, empowers Fire) → Boss (Devourer) → Apex → Final Boss.



Outcome: wins on high reaction damage; fragile HP kept alive by careful play.

11.2 Example Run B — "The Sustain Tank" (Hard, Architect)





Picks defense-heavy nodes: Rest frequently, buys healing, grabs Tidal Shell + Living Root.



Takes Hard for +20% gold; spends on rerolls and healing.



Outcome: survives long battles by out-tanking; lower damage, slower but reliable.

11.3 Example Run C — "The Glass Cannon" (Nightmare, Berserker)





Hunts Elites for loot; takes risks; builds toward Tetris + line-clear damage.



Outcome: high burst, but Nightmare enemy damage punishes mistakes; a single bad drop can end the run.



12. Balance and Exploit Review

12.1 Identified risks and solutions [P]







Risk



Problem



Solution





Infinite gold



Relic gold loops



No streak bonus [C]; gold bonuses only multiplicative from drops; no gold-generation relics with zero cost





Non-stackable stacking



revive/once-battle multiply



Scale an amount via stars, never stack the trigger





Overpowered combo



Glass cannon + sustain



Conditional relics (below 50% HP) conflict with full-HP healing; cap effective DR at 60%





Permanent progression exploit



meta currency farming



Milestone perm currency is capped per run; completion bonus once per run





Difficulty spike



Nightmare elites



Extra abilities are telegraphed by reveal (they appear during combat, not previewed) [C]; player sees counters





Excessive healing



shop heal spam



Can't buy at full HP; heal amount fixed, price scales with act





Run-breaking board effects



boss Quake/Hunger



Always recoverable by line clears; effect duration capped





Unclear reward interaction



Relic vs equipment pools



Pools always separate; one category per Normal/Elite reward [C]

12.2 Remaining balance questions [U]





Exact numeric values (HP, gold, prices, scaling constants) — to be tuned from a playable.



Whether DR has a hard cap.



Whether crit is a separate stat or derived.



13. Integration Contracts

13.1 With the Tetris board and pieces





All board-affecting effects (Bridge, Landing Pad, gravity, ghost guide) must preserve the 10×24 board, true-random generation, classic rotation, no Hold, 3-preview — none of these may be changed.



Eternal Loop (extra reaction trigger) must be evaluated inside the sequential reaction resolver (§4.5 of Handoff), not as a new subsystem.

13.2 With elemental identities and reactions





Class/relic/equipment elemental bonuses key off the fixed piece→element mapping [C]. No effect may change which piece is which element.



Reaction relics multiply into the reaction damage formula's multiplier term (§27.7 [P]).

13.3 With line-clear combat damage





Line-clear equipment multiplies into the line-clear formula's LineBonus term (§27.7 [P]).



Berserker Rage, Storm Heart, Apex Engine, Singularity Cell all feed LineBonus; they are additive with each other.

13.4 With player HP and enemy HP





Class starting HP, relic survival effects, and shop healing all feed the single player HP pool [C].



Enemy HP/damage scaling (§9.2) must be centralized so classes/relics/difficulty compose predictably.

13.5 With The Weave (Meta Upgrade tree)





Permanent currency is spent in The Weave [C]; run rewards feed it via milestones.



The Weave's backpack-expansion nodes (Packing Prowess, Gear Vault) set the backpack bases this document uses (8 base).



No run-scoped system (gold, relics, equipment, buffs) may be purchased or modified by The Weave outside permanent unlocks [C].

13.6 With save/persistence





Save schema must separate persistent (perm currency, Weave state, unlocked classes, backpack caps) from run-scoped (gold, relics, equipment, buffs, map, HP, class, difficulty) [C / §27.21 P].



Auto-save at node clear, shop entry/exit, combat start; save on background [P].



14. Confirmed Decisions Preserved





All constraints listed in §1.3 (Tetris, elements, reactions, line clears, enemies, counters, formation, phases, difficulties, equipment, rarity, rewards, buffs, gold/perm separation, shops) [C].



Enemy attacks not telegraphed; counters visible and pausing; disabling rules; defeat/intro rules [C].



Gold economy details (multiplicative bonuses, no streak, presentation) [C].



Meta tree structure (Central Hub + 4 branches + per-branch lengths) [C].

15. New Proposals Awaiting Approval





8-node map catalogue (adds Rest; finalizes the §7.1 suggestion list)



3-Act × 9-floor × 3-column grid map model



Full class roster (6 classes, 4 starting)



Relic categories + expanded catalogue + non-stackable star rule



Tetris Equipment categories + expanded catalogue



Shop healing stall



Gold sink budget + pricing constants



Difficulty identities + scaling formulas



Reward matrix + milestone list



Full 3-element reaction table and combat formula values (from §27, re-referenced)

16. Unresolved Questions





Exact numeric balance values (all [P] numbers)



Full boss-relic catalogue



Full special-treasure list



Full event catalogue (only 5 drafted)



Whether DR has a cap; crit derivation



Exact milestone list and perm-currency rewards



Map node probabilities final tuning

17. Potential Balance Problems





Glass-cannon + sustain overlap (mitigated in §12.1)



Nightmare difficulty spike



Economy inflation if elite-farming is too rewarding



Non-stackable relic scaling edge cases

18. Recommended Implementation Order





Core Tetris board + piece + rotation + touch controls (dependency: everything)



Elemental reaction resolver + damage formula (dependency: combat)



Enemy system + counters + combat resolution sequence (dependency: battle)



Player HP, damage, healing (dependency: survival)



Map generator (node grid + connectivity) (dependency: run flow)



Rewards, buffs, gold, shops (dependency: economy)



Relic + Tetris Equipment systems (dependency: loot)



Classes (dependency: combat + loot)



Difficulty scaling (dependency: enemies + HP)



Run lifecycle + save (dependency: all)



Meta Upgrade tree "The Weave" integration (dependency: permanent progression)

19. Dependencies Between Development Milestones





Milestone A (Core): Tetris + reactions + enemies + HP → playable single battle.



Milestone B (Run): A + map + rewards + gold + shops → playable single run.



Milestone C (Meta): B + classes + relics + equipment + difficulty + save → full game loop.



Milestone D (Polish): C + The Weave integration + events + special treasure + balance pass.

Each milestone is a review gate for the owner; nothing is implemented automatically.



End of docs/RUN_PROGRESSION_DESIGN.md
 
