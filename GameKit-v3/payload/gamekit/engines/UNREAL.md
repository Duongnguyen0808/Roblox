# Unreal Engine adapter

Find the .uproject, engine association, target platforms, plugin set, module boundaries and active map. Check the team's source control locks and local modifications before opening shared binary assets. Resolve whether the behavior belongs to a C++ class, Blueprint, class default, data asset or placed instance. Use the supported editor for .uasset and .umap changes. Avoid blind textual edits or generic merges of binary assets.

For UI, inspect the owning player, widget focus, input mode and safe region. For multiplayer, verify server and client responsibilities with the project's Play In Editor configuration, then test a packaged build where available. Check for actors surviving travel, timers left active after teardown and accidental persistent defaults. Compare source changes, asset checkouts and external actor files. Use the team's supported build, cook and test paths. Record target version, map and unsaved work during handoff.

Reference: https://dev.epicgames.com/documentation/en-us/unreal-engine/source-control-in-unreal-engine
