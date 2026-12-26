---
name: game-performance
description: "Profile frame spikes, mobile memory and rendering costs. Use for FPS drops, memory leaks, stutter, streaming and mobile device budgets."
---

# Compare equivalent runs

1. Record hardware, OS, build, resolution, graphics settings, player count, camera path, session temperature and workload. Choose a real baseline device. Run a cold-start case separately from steady play. Use the same warm-up and route, then repeat trials. Label simulator-only results.
2. Pick a target from the project. A 60 FPS interval is about 16.67 ms, 30 FPS about 33.33 ms. Record median and p95 frame time, worst spikes, memory before and after repeated cycles and time to interaction where measurable. Separate render, simulation, network and asset load. Pair measurements with visible outcomes.
3. Change a single suspected cause in a disposable build. Test a lower render resolution for fill cost, fewer transparent layers for overdraw, a fixed NPC count for simulation, reduced UI invalidation for layout or one streamed area for load. Confirm the bottleneck in the engine profiler. A capped frame rate can hide extra work.
4. Favor shorter lifetimes, fewer overlapping particles, shared textures and appropriate collision complexity. Make state updates event-driven when useful. Pool only after observing churn and test reset behavior. For streaming, handle unloaded targets and re-entry. Avoid blanket quality changes that hide important cues.
5. On Roblox use MicroProfiler for spikes and a real client for thermal and memory behavior. Device emulation mainly verifies layout and input. Compare Graphics Quality settings without replacing engine scaling or overriding personal preferences.
6. Retest with the same route. After repeated open/close and spawn/despawn cycles, distinguish a stable cache from sustained growth. Report before, after, quality tradeoff, uncertainty and next experiment. Do not extrapolate to all phones.

The optional distribution tool `tools/frame_report.py` summarizes measured per-frame CSV data. For measurements use `gamekit/templates/PERF.md`. Never mix the included synthetic test files with benchmarks.
