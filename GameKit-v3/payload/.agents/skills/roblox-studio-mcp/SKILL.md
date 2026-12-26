---
name: roblox-studio-mcp
description: "Connect Studio, inspect places and verify sync ownership. Use with Roblox Studio MCP, Rojo, live instances, Playtest or missing Studio tools."
---

# Work on the correct place

1. Check the active client's tool list and current input schemas. On the computer running Studio open the test place, enable Studio as an MCP server and select that client in Quick Connect if needed. Check the existing server before adding another. A plugin is optional for this route.
2. Request a read-only list of open Studio sessions using the exposed listing tool, often list_roblox_studios. Match the intended place, experience and current studio_id. Recheck after reopening, changing places or switching clients. Resolve ambiguous targets before writing. Never use a cached session ID blindly.
3. Locate only the relevant parent, class, properties, script and immediate dependencies. Check editor versus play mode, client versus server and source mapping. For Rojo read the actual project mapping and preview the affected subtree. For editor-owned objects preserve a scoped baseline. Avoid editing disposable runtime clones as a permanent fix.
4. Check `gamekit/PROJECT.md` and any v1 protections. Confirm whether an import, sync, parent move, linked package update or material edit would also change excluded descendants. Isolate a safe test object. Review scripts embedded in assets without executing them. Do not expose tokens or private player data.
5. Use available tools for the narrow authorized change. Verify resolved properties and runtime behavior. Close only playtests you started. Reconfirm the source after leaving play mode. Capture comparable frames and a short clip for timing when supported. Keep production data and publishing outside ordinary tests.
6. If a client lacks a tool, state the exact missing capability and provide the manual test. A configured server entry does not prove a live connection. After a switch, verify the new client can list the intended place before proceeding. Consult `gamekit/engines/ROBLOX.md`.
