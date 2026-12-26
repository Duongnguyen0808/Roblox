# Source notes and implementation decisions

Reviewed for the 2.0 package on 2026-12-25. These links support specific choices. The kit contains original guidance and small teaching utilities. It does not vendor the projects below. Recheck engine versions, tagged sources, licensing, platform policies and support status before adopting a dependency. URLs pointing at branches may change.

## Shared discovery and client differences

| Upstream | Decision in this kit |
|---|---|
| [OpenAI skill discovery](https://developers.openai.com/codex/skills/) and [project instructions](https://developers.openai.com/codex/guides/agents-md/) | Use short project rules, one folder per skill and explicit Codex invocation. Check overrides. |
| [Google discovery](https://antigravity.google/docs/customization-discovery/), [skills](https://antigravity.google/docs/skills/) and [slash commands](https://antigravity.google/docs/slash-commands/) | Share AGENTS.md and .agents/skills. Generate a leading slash invocation for current Antigravity clients. Avoid duplicate global installs. |
| [Codex model controls](https://learn.chatgpt.com/docs/models?surface=cli), [Antigravity models](https://antigravity.google/docs/models/) and [CLI effort](https://antigravity.google/docs/cli/commands/effort/) | Let the user select the model. Keep a deep-review prompt independent of provider configuration. |
| [Studio MCP](https://create.roblox.com/docs/studio/mcp), [official plugin](https://github.com/Roblox/roblox-studio-agent-plugin) and [Antigravity MCP](https://antigravity.google/docs/mcp/) | Prefer Quick Connect. Inspect the tool list and target in each client. Avoid hard-coded paths, duplicated registrations and auto-executing workspace hooks. |

## Open-source implementation patterns

| Project and useful entry point | Applied lesson | Limit |
|---|---|---|
| [Rojo project model](https://github.com/rojo-rbx/rojo/blob/master/src/project.rs) and [Roblox Rojo overview](https://create.roblox.com/docs/projects/rojo) | Trace actual instance-to-file mapping and review a proposed sync near protected descendants. | Do not introduce Rojo just to install instructions. Check the team's sync direction and version. |
| [RbxUtil Trove](https://github.com/Sleitnick/RbxUtil/blob/main/modules/trove/init.luau) | Group object and connection cleanup by lifetime. Explicitly handle teardown of nested effects. | Reuse the project's existing cleanup abstraction. Validate cleanup behavior and order for your version. |
| [ProfileStore implementation](https://github.com/MadStudioRoblox/ProfileStore/blob/main/ProfileStore.luau) | Handle the end of a session and stop stale writes. Test a handoff between owners. | Session ownership does not prove that an external purchase was durably delivered. Never replace a live storage implementation casually. |
| [Ripple](https://github.com/littensy/ripple) | A moving goal and a time-bound tween solve different motion problems. Check interruption and disposal. | Use built-in interpolation for simple cases. No library is required. |
| [React Luau](https://github.com/Roblox/react-luau) | In a mounted UI trace the owning view, state and cleanup. | This repository is a read-only mirror. Match the existing package version. |
| [Godot platformer player](https://github.com/godotengine/godot-demo-projects/blob/master/2d/platformer/player/player.gd) | Test jump release and physics behavior across frame rates. | Use a branch compatible with the project's Godot major version. |
| [TestEZ](https://github.com/Roblox/testez) and [StyLua](https://github.com/JohnnyMorganz/StyLua) | Preserve existing test runners and check the scoped diff before formatting. | TestEZ is archived. No default install is recommended. Formatting alone proves no runtime behavior. |

## Engine references

- Interface decisions draw on [cross-platform controls](https://create.roblox.com/docs/projects/cross-platform), [size modifiers](https://create.roblox.com/docs/ui/size-modifiers) and [device simulation](https://create.roblox.com/docs/studio/device-simulator). Simulator controls vary with Studio versions.
- Visual recipes use [particles](https://create.roblox.com/docs/effects/particle-emitters), [animation events](https://create.roblox.com/docs/animation/events), [artist conventions](https://create.roblox.com/docs/onboarding/artists) and [PBR](https://create.roblox.com/docs/art/modeling/surface-appearance). Counts, timing and layout dimensions in the recipes are starting points chosen for this kit.
- Multiplayer and save reviews refer to [the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary), [data stores](https://create.roblox.com/docs/cloud-services/data-stores) and [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService). Review current platform rules before any transaction change.
- Verification uses [Studio test modes](https://create.roblox.com/docs/studio/testing-modes), [performance design](https://create.roblox.com/docs/performance-optimization/design) and [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler).
- Other engine notes rely on [Unity asset metadata](https://docs.unity3d.com/6000.0/Documentation/Manual/AssetMetadata.html), [Godot scene trees](https://docs.godotengine.org/en/stable/tutorials/scripting/scene_tree.html), [Unreal source control](https://dev.epicgames.com/documentation/en-us/unreal-engine/source-control-in-unreal-engine) and [browser frame callbacks](https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame).

The checkpoint file format, project profiles, one-writer practice, prompt templates, experiments and retry fixtures are design choices in this kit. They do not represent vendor-enforced guarantees.

## Blender and modular Roblox integration

- [Background CLI](https://docs.blender.org/manual/en/latest/advanced/command_line/arguments.html) and [glTF export](https://docs.blender.org/manual/en/4.3/addons/import_export/scene_gltf2.html)
- [Blender to Studio](https://create.roblox.com/docs/art/blender), [Importer](https://create.roblox.com/docs/studio/importer), [mesh requirements](https://create.roblox.com/docs/art/modeling/specifications)
- [Studio MCP Open Cloud permissions](https://create.roblox.com/docs/studio/mcp-open-cloud), [ModuleScripts](https://create.roblox.com/docs/scripting/module), [server templates](https://create.roblox.com/docs/reference/engine/classes/ServerStorage) and [pivots](https://create.roblox.com/docs/reference/engine/classes/PVInstance)
