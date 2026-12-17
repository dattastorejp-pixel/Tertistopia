# Tempest Branch — Owner-Confirmed Decisions

**Status:** Design decisions approved by the project owner on 2026-12-17. Design documentation only; no gameplay implementation is implied.

## Branch structure

- Tempest target: 57 nodes total.
- 2 prerequisite nodes: Swift Flow and Quick Hands.
- 1 Grand Keystone: Storm Heart.
- 12 shared-trunk/optional nodes, including Gale.
- 2 mutually exclusive refundable specialization choices: Storm Surge and Chrono Coil.
- 20 dependent nodes in each specialization.
- The shared prerequisite spine and specialization topology are recorded in `meta_upgrade_node.md` when the complete Tempest catalogue is integrated.
- External Central Hub prerequisite links for Swift Flow and Quick Hands remain unresolved. Do not invent Hub node IDs.

## Storm Surge — confirmed owner decisions

The project owner has confirmed all three decisions below:

1. **Damage scope: both.** Storm Surge's stacking damage bonus applies to both reaction damage and line-clear damage.
2. **Maximum stacks: unlimited.** Storm Surge has no base maximum stack cap.
3. **Timer behavior: pause.** Each stack has its own independent 10-second timer. Timers advance in gameplay time and pause while gameplay is paused or suspended.

### Storm Surge behavior

- Each player piece settlement that clears at least one line grants one base Storm Surge stack. Clearing multiple lines in the same settlement still grants only one base stack.
- Base bonus: +5% damage per active stack, applying to both reaction damage and line-clear damage.
- With SS-01 (Crest Momentum), the bonus becomes +7% per active stack, applying to both damage scopes.
- Each stack has an independent 10-second gameplay-time timer.
- Unexpired stacks persist across wave transitions.
- All Storm Surge stacks are cleared when the battle ends.
- No maximum stack limit is applied.
- The pause/suspension behavior is owner-approved, not a proposal.

## SS-12 — Surge Capacitor

The previously proposed effect, “increase Storm Surge maximum stack cap by +2,” is obsolete because Storm Surge has no maximum stack cap.

- Keep node ID `SS-12`, name `Surge Capacitor`, and its current position in Storm Surge Lane A for now.
- Its replacement effect is intentionally **TBD**.
- Do not invent or implement a replacement effect until the complete branch node set has been reviewed.
- SS-13's existing prerequisite relationship remains unchanged for now.

## Other preserved Storm Surge nodes

- SS-04 (Chain Gust), SS-06 (Tempest Vanguard), SS-10 (Twin Gale), SS-18 (Maelstrom Core), and SS-20 (Supercell Ascendant) continue to grant stacks under their individually specified triggers.
- Every granted stack follows the same independent 10-second timer, pause behavior, wave persistence, and battle-end cleanup.
- No node may introduce a hidden stack cap.
- SS-12 must not enforce a cap while its replacement effect is TBD.

## Implementation dependencies and status

- Both damage systems must consume the active Storm Surge damage modifier: reaction damage and line-clear damage.
- The modifier must be evaluated consistently with other applicable damage bonuses; exact global bonus ordering remains an implementation specification task.
- Stack instances and their independent gameplay-time timers must be tracked separately.
- Pause and suspension must stop timer progression; resuming gameplay continues each timer from its remaining duration.
- Wave transitions must preserve unexpired stacks and timers.
- Battle end must clear all stacks and timers.
- Automated tests must cover both damage scopes, SS-01's +7% per-stack value, unlimited stacking, independent timers, pause/resume, wave persistence, and battle-end cleanup.

**Implementation status:** These are approved design decisions only. Storm Surge, its timers, damage integration, and SS-12's replacement effect are not implemented or gameplay-tested.
