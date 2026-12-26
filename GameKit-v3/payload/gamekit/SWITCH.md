# Switch clients in the same workspace

**Pause prompt**

> Use game-handoff. Save a compact checkpoint in gamekit/HANDOFF.md. Record the real diff, pending editor state and smallest remaining test. Stop your writes and mark READY only when the task is safe to transfer.

**Resume prompt**

> Read AGENTS.md, gamekit/PROJECT.md and gamekit/HANDOFF.md. Use game-handoff. Reconcile the actual changes and current editor first. Preserve all teammate edits. Continue the first unverified step and report evidence.

**Abrupt cutoff prompt**

> The previous agent stopped mid-task. Recover from the current files and editor even if the note is stale. Check for ongoing writers and already applied operations. Do not repeat external actions. Verify the smallest safe step and continue the requested work within scope.

## Optional local snapshot

From the project root run `python gamekit/checkpoint.py record -- <file1> <file2>` with actual exact file names before working. Use `python gamekit/checkpoint.py check` after switching. Replace `python` with `py -3` on Windows if appropriate. Choose files inside the working copy. A missing file is a useful baseline for an expected creation. Save the original baseline until differences have been reviewed. A new record needs `--replace` when one exists. Review any changes before replacing the baseline.

Snapshots contain paths and fingerprints. Keep `gamekit/.local/` private. The helper cannot see any other file, running jobs, live objects, ownership or unpushed edits on another machine. It does not lock, back up or restore content. If tools are unavailable, compare status, narrow diffs and editor properties manually. When moving to another machine, transfer authorized source changes and the handoff through your normal team process. Verify the receiving checkout and place independently.
