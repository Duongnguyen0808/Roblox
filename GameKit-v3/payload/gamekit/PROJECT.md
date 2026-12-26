# Project facts

Replace unknowns from verified evidence. Read only the relevant manifest, build task, current scene and nearest example. Do not reorganize the project to match this file.

| Decision | Verified value |
|---|---|
| Engine, version, target scene/place, branch | Unknown |
| Platforms, minimum device, orientation, inputs | Unknown |
| Player languages, font coverage, accessibility settings | Keep existing choices |
| Genre, player goal, camera, art direction | Follow the game |
| Editable source vs generated or live objects | Unknown |
| Tests, build and sync commands with working directory | Unknown |
| Test save namespace, deployment boundary | Use disposable data only |
| Owners and protected paths, IDs, instances, shared APIs | Preserve all known team exclusions. Clarify uncertain areas before touching them. |
| Current task and writer | See HANDOFF.md |

For editor-specific work consult only the matching file under `gamekit/engines/`. If v1 files exist, retain restrictions in `ROBLOX_AI/PROTECTED_AREAS.md` and reconcile pending work in `ROBLOX_AI/TASK_STATUS.md` before changing the game.
