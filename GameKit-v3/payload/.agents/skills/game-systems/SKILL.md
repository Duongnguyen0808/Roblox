---
name: game-systems
description: "Implement state transitions, AI behavior and game rules. Use for mechanics, combat, NPC navigation, interaction, quests and state machine bugs."
---

# Make a rule observable

Trace input, intent validation, authoritative transition, resulting events, presentation and cleanup. Name the owner of each state. Check existing code for an equivalent feature before adding abstractions. Make the smallest change to a testable rule. Separate pure decisions from time, storage, effects and networking where the project allows.

| Door state | Input or event | Guard | Next state | Side effect |
|---|---|---|---|---|
| Closed | Interact | Permission, range and available | Opening | Start one visual transition |
| Opening | Repeated intent | Same action | Opening | Ignore duplicate |
| Opening | Timer completes | Current generation | Open | Apply gameplay collider policy |
| Open | Close request | Path clear | Closing | Begin closing |
| Closing | Obstruction | Still occupied | Opening | Reverse safely |
| Any | Unload | Owner matches | Released | Disconnect, cancel and release |

Treat this as an example. Define what happens on timeout, invalid input, late completion, interruption, owner disconnect and restart. Use simulation time for gameplay and presentation time for interpolation. Keep reproducible random seeds for test fixtures, respecting the existing engine clock.

For NPCs start with patrol, investigate, act, recover and return. Give each a clear exit condition. Replan on meaningful target change or path blockage. Bound retries, stagger expensive sensing, avoid one path request per render frame and define a safe response to unreachable targets. Test a removed target and blocked path.

For an ability or quest define eligibility, accepted action ID, cost, cooldown, completion and cancellation/refund policy. A late callback from an earlier round must not mutate the new one. Test duplicate, unavailable resource and re-entry. Leave a small transition table and the actual tests that protect the changed invariant.
