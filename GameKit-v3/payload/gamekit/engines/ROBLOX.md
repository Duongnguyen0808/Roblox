# Roblox project adapter

## Establish the edit target

| Signal | Decide before writing | Validate after writing |
|---|---|---|
| Live Studio only | Confirm place, session ID, mode and editable source object. Capture a local backup if authorized. | End your test. Confirm the source still contains the edit. |
| Rojo mapping | Locate the selected project JSON, mapped path, direction, ignore policy, generated files and active sync process. | Review proposed changes in a disposable place. Verify the expected instance path and class. |
| Hybrid | Map each target individually, including editor-owned geometry under synced parents. | Compare both the source diff and the live subtree. Check for unintentional removals. |
| Exported place or linked package | Confirm the owner, revision and whether this file is authoritative. | Reopen an isolated copy and check references. Do not publish a package from a test. |

Before using the installer in a project that syncs its root, confirm kit files stay outside mapped gameplay content. If the entire root is mapped, use a separate local workspace for these instructions and target Studio through a verified connection. Never assume a folder called src exists.

## Implementation review

- Trace the current bootstrap and require graph. Keep secrets and authority on the server. Treat shared modules as visible to clients. Separate state, validation and presentation where practical.
- Check whether a UI is cloned from StarterGui, generated at runtime or mounted by a framework. Inspect the player's rendered tree and edit the owning source. Exercise reset and respawn.
- For temporary effects, hold a cleanup handle for every signal, task, instance and pending callback. Cancel old work before reusing pooled state. Avoid retaining removed characters or streamed-out targets.
- For animation, verify rig and experience ownership before diagnosing a failed load. Test visibility with a second client. Do not infer replication from a single local capture.
- For game saves, a second place in the same experience can share storage. Use mocks or a separate test experience. Do not enable access to live data just to run a test.
- For multiple players, compare owner, observer and server views in Studio. Test destruction, re-entry, late joins and streamed-out dependencies. Use a real device for frame and memory conclusions.

## Read-only connection check

> List available Studio windows, the active test target and the inspection, screenshot and playtest capabilities you actually have. Do not open, run or modify anything. If there are multiple targets, wait for target selection before any write.

Use `roblox-studio-mcp` for connection and sync issues. Consult `game-data` for grants and `game-network` for remote actions. Prefer the project's pinned tooling, test scripts and dependency lockfile. No new framework is required.
