---
name: game-design
description: "Prototype a loop, level, encounter or progression curve. Use for game concepts, level pacing, difficulty, rewards, onboarding and playtest design."
---

# Test the smallest playable idea

Write the player verb, meaningful choice, visible result, cost of failure and retry path. Define a question that a playtest can answer. Reuse the current art direction and controls. Build one original slice with a beginning, a decision and an outcome. Delay broad content generation until this slice can be evaluated.

| Genre | Prototype | Failure to look for | Observe |
|---|---|---|---|
| Obby or platformer | One readable jump and checkpoint | Unclear landing or long retry | Time to retry, misses by approach |
| Simulator or tycoon | Earn, choose upgrade, see outcome | One dominant choice or idle dead zone | Time to first meaningful choice |
| Tower defense or strategy | Two placements and one wave | Mandatory optimal tile | Viable choices and leak cause |
| Combat or action RPG | One telegraph, response and recovery | Outcome precedes warning | Time from first readable cue to result |
| Racing | One corner, checkpoint and recovery | Unclear line or unfair reset | Missed gates and reset positions |
| Puzzle or narrative | Teach rule, then test a variation | Guessing or soft lock | Hints, restarts and explanation |
| Horror or exploration | Landmark, tension cue and safe route | Darkness removes navigation | Route recognition with sound off |
| Social or roleplay | Join, interact, leave | Unwanted repeated interaction | Opt out, rejoin and privacy behavior |
| Sandbox or builder | Preview, place, undo and reload | Ambiguous ownership or lost edits | Correct restore and invalid placement |

For hybrids select the loop being modified. Keep input skill separate from progression. Estimate time to reach a target with `max(0, cost - balance) / netEarnRate` only for a positive constant net rate. A zero or negative rate needs another viable path. Simulate the actual discrete rewards, caps and sinks before tuning. Label assumptions. Prefer transparent rewards and deliberate player choices.

Observe a first-time player without coaching when possible. Record the first point of confusion and one success criterion. Change one variable, rerun and keep the more legible version. If there are no player observations, report a hypothesis and the next experiment.
