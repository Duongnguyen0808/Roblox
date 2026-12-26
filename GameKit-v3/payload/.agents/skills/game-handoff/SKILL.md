---
name: game-handoff
description: "Transfer work between agents and recover interrupted edits. Use for quota limits, context reduction, checkpoints, agent switches and crash recovery."
---

# Resume one task safely

Read `gamekit/PROJECT.md` and `gamekit/HANDOFF.md` in the project root. Check the current workspace, branch, actual editor target and who is writing. If a file is absent, recover available facts from the user, files or editor. Keep unknowns explicit.

## Before working
1. Record the objective, one pass condition, writer and time, source of truth, allowed paths and pre-existing dirty paths. In Git use `git status --short --untracked-files=normal`, `git diff --stat` and `git diff --cached --stat`. Inspect relevant untracked files separately. For a live editor record an authorized local backup or revision and object identities. Use exact paths for later diffs.
2. Keep one writer on a shared worktree or live editor. A status line is advisory. For each substantial edit set ACTIVE and write the intended change and next test before making it.
3. After each milestone replace the short checkpoint with observed edits, partial side effects, failed approaches and evidence. Avoid append-only logs, huge dumps and prompt history. Use a focused skill and inspect one caller and one implementation before expanding.

## Switch or recover
- Planned switch: finish or pause owned tools, record unsaved editor work, stop further edits and mark READY. Keep one next action and a reversible patch boundary. Never silently commit or reset.
- Abrupt cutoff: assume the last note may predate a write. Check running jobs, ownership, editor state and relevant staged, unstaged and untracked changes. Verify the old writer has stopped before taking over. If ambiguous, continue read-only analysis and isolate the unresolved action. Never reissue a purchase, migration, publish, teleport or import on the strength of a note.
- Reconcile the base, changed paths, assets and test history. In another checkout, verify the patch actually arrived. A matching commit alone omits local changes. Reconfirm editor IDs and any unsaved changes. Preserve unrelated work. Re-run the smallest safe check to distinguish completed from pending work.
- Mark ACTIVE with the new writer after reconciliation. Continue at the first unverified step. Mark DONE with evidence or BLOCKED with a concrete dependency. Keep handoff under roughly 200 words when possible.

For a compact recovery prompt and optional local snapshot see `gamekit/SWITCH.md`. The helper tracks local files only. A handoff transfers facts and progress. Account allowances, chat context and tool permissions remain separate.
