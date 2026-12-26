# GameKit 3.0
Vietnamese prompt builder, English agent instructions. Start with BAT_DAU.txt. Open HarborDemo.rbxlx separately in Studio. example-output/HarborStall.glb is ready for an import trial. See payload/gamekit/blender/PIPELINE.md and payload/gamekit/example/ARCHITECTURE.md. The sample is isolated. Do not replace the main game project file.

For existing version 2 workspaces, the optional --upgrade-v2 flag replaces only the verified original, unmodified root AGENTS.md after saving a backup. --keep-existing preserves all other conflicting files. Merge any custom policy by hand. The ordinary installer without --upgrade-v2 never replaces rules.

Start by opening **START_HERE.html** in a browser. It builds prompts offline. Install the contents of **payload** once per workspace using [Windows setup](guides/WINDOWS.md) or the manual steps there. Keep the unpacked distribution outside the game. No account changes, global skill install or new game framework is required.

## Pick the right profile

| Project | Choice | Effect |
|---|---|---|
| Your existing fishing game | `fishing` | Preserves teammate ownership of fish assets, scripts and data, including indirect edits. Keeps Vietnamese player text. |
| A new or unrelated game | `general` | Inherits that game's art, localization, ownership and toolchain. |

**Upgrading from the earlier Roblox kit?** Keep your current AGENTS.md and team notes until you reconcile them. The installer can add missing files without overwriting existing ones. See the [v1 migration checklist](guides/WINDOWS.md#upgrade-from-v1).

## First session

1. Open the game root. In START_HERE choose the active client and **Khảo sát dự án**. Confirm the real source, test target and protected areas. Save only verified facts in `gamekit/PROJECT.md`.
2. Choose one task and enter your desired outcome. Give the agent the current screenshot and a permitted reference when the task is visual. Start with one screen, cue or gameplay action.
3. For multi-step work, require a short checkpoint before the first significant edit and after milestones. Keep one writer per shared editor and worktree.
4. On a planned switch choose **Tạm dừng để bàn giao**, stop the old writer, then **Tiếp nhận công việc** in the same workspace. After a sudden cutoff choose **Khôi phục sau gián đoạn**. Use the [handoff guide](payload/gamekit/SWITCH.md) for examples.

## What goes where

- `payload/AGENTS.md` contains shared operating rules. `payload/.agents/skills/` holds 13 focused skills. Each has a SKILL.md and optional Codex display metadata.
- `payload/gamekit/` contains the project facts, checkpoint, templates, recipes and targeted notes for Roblox, Unity, Godot, Unreal, browser games and other engines. Roblox receives the most detailed integration. Other engines use the project's existing tools.
- [Task prompts](guides/PROMPTS.md) and [reasoning guide](guides/WORKING-STYLE.md) show how to narrow a task, investigate a difficult defect and reduce repeated reads.
- [Sources](guides/SOURCES.md) maps selected upstream projects to decisions. No third-party code, assets or packages are installed.
- [Verification](guides/VERIFY.md) covers the local tests, sample reward model and CSV frame-time report. The installer and checkpoint use the standard library. The 3D tools run under Blender using its embedded Python, bpy and NumPy. They are optional.

The kit provides instructions and local utilities. It cannot select a paid model, replenish quota, synchronize chats, lock a live editor, grant asset rights or certify an untested build. Use the same installed workspace in both clients. English instructions leave player-facing text and the user's preferred chat language intact.
