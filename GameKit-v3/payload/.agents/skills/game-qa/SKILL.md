---
name: game-qa
description: "Reproduce regressions and check builds before release. Use for bug isolation, regression checks, build validation and release decisions."
---

# Produce evidence proportional to the change

Reproduce the issue on a known scene, build, device, language and input method. Write exact steps and one expected observation. If the original failure cannot be reproduced, say so. Inspect the smallest relevant diff. Use existing test commands from the project or CI and report the actual outcome.

| Risk | Minimum useful evidence |
|---|---|
| Pure rule | Normal, boundary, rejected and repeated case |
| Layout | Smallest supported safe area, large text, focus, re-entry and matched captures |
| Animation or VFX | Clip or live observation across trigger, interrupt and cleanup |
| Multiplayer | Host and participant observations, join late, disconnect, reconnect |
| Save or purchase | Isolated old data, retry, interrupted operation and restored state |
| Performance | Comparable target-device captures, frame times and memory |
| Build | Open the correct artifact in a clean test environment and exercise the changed path |

Mark PASS, FAIL, BLOCKED or NOT RUN per check. A successful compile only proves compilation. Capture a compact error excerpt and isolate one hypothesis per experiment. Rerun the original reproduction after a fix. Preserve unrelated changes. Check protected file paths and live objects separately.

Before a requested release, confirm artifact, target, version, access, asset rights, migration readiness and rollback plan. Stage in a disposable environment when available. Define a stop condition and recovery owner. A release review does not authorize deployment. Use `gamekit/templates/QA.md` when the task has multiple checks.
