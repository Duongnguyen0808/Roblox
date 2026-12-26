# Roblox module standard

Use this as a default for new features. Extend an existing composition root before introducing another. The included demo is standalone. Do not replace your game project JSON, map the whole kit into the DataModel or copy the sample boot scripts into a working game indiscriminately.

| Responsibility | Example | Rule |
|---|---|---|
| Server entry | src/server/Main.server.luau | Read settings, connect modules, start once. Keep asset construction out of the entry. |
| Feature service | src/server/Market.luau | Own the world instance and collision. Expose start and stop. Preserve unrelated instances. |
| Art adapter | src/server/PropSpawner.luau | Create a clone from a script-free template or return a visible fallback. Keep the original intact. |
| Client entry | src/client/Main.client.luau | Mount the local view and bind disposal. |
| Presentation | src/client/MarketView.luau | Listen to a prompt, display a local hint, retire old callbacks. No currency or trusted state changes. |
| Shared contract | src/shared/Catalog.luau | Constants and public identifiers only. Never store a secret or authoritative save here. |

Prefer feature names and explicit calls. Require modules by instance. Avoid circular imports and initialization side effects. Give any module that owns connections, instances or loops a cleanup path. Keep collision independent from decorative meshes. Use another module for an NPC or item only when it has a separate responsibility. The server validates entitlement, range and prices for real transactions. No Remote is required to show this sample's local hint.

## Try it in an isolated Studio place

1. Open HarborDemo.rbxlx from the extracted distribution in Studio. Press Play. The demo creates a simple striped placeholder at runtime. Approach the counter and interact. The hint distinguishes the placeholder from the imported prop. Stop Play.
2. In edit mode import example-output/HarborStall.glb with File > Import. Check the asset owner, scale and publishing switches. Select the root Model or MeshPart, name it HarborStall, and move it into ServerStorage > GameKitTemplates. Avoid an extra Folder wrapper. Keep only one template in this location. Do not put a raw disk path in Luau.
3. Press Play again. Verify Workspace > GameKitHarborDemo has VisualSource set to Imported. Check the counter fits the collision proxy. If it faces away, set yawDegrees to 180 in ReplicatedStorage > GameKitShared > Catalog. The example normalizes horizontal width to 9 studs. Verify placement with a second client if needed.
4. The XML place embeds the six scripts. Changes in these files do not automatically update it. For a source-first workflow use the example default.project.json only against a separate test baseplate with a floor and spawn. It maps scripts only. Check your Rojo version supports .luau. Preserve the existing game mappings.
5. Studio-only alternative: in a new baseplate create ServerScriptService/GameKitServer, ReplicatedStorage/GameKitShared and StarterPlayer/StarterPlayerScripts/GameKitClient as folders. Use a Script named Main in GameKitServer, a LocalScript named Main in GameKitClient and ModuleScripts named Market, PropSpawner, MarketView and Catalog in their corresponding folders. Paste the matching sources. Create ServerStorage/GameKitTemplates for the optional model.

For your own templates review ownership, scripts, constraints, pivot and scale. This example is for static, upright props aligned to world axes. It anchors all visual parts. It must not be used on animated characters, fish or vehicles. Replace the demo with an integration through the game's existing entry points only after checking the actual layout.
