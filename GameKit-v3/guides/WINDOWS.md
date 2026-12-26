# Windows setup

For the 3.0 Blender demo and stock 2.0 upgrade see BAT_DAU.txt first. The optional --upgrade-v2 flag explicitly opts in to replacement of the unmodified 2.0 root rules with a backup. Without it, existing files are preserved.

Use a local client on the computer running the editor for direct Studio access. Keep the ZIP and its extracted folder outside the game. Open **START_HERE.html** or read the Markdown in a code editor. Close background writers before installation. First confirm the target folder is outside any automatic import or sync mapping that would send these files to the game. A separate local instruction workspace works for a Studio-only place.

## Install without Python

1. Open the extracted `payload` folder. In Explorer enable Hidden items if needed. Copy its `AGENTS.md`, `.agents/skills/` and `gamekit/` into the project root. Copy only missing files. Merge existing rules and changed skill folders manually. Keep the dot in `.agents`. The final path must be `<project>/.agents/skills/game-handoff/SKILL.md`.
2. For the fishing game append the contents of `profiles/fishing.md` once to the project's `gamekit/PROJECT.md`. For another game record its own exclusions there. Preserve teammate restrictions already in force.
3. Open the same project folder in both clients. Continue with the discovery checks below.

## Optional installer

Run PowerShell in the extracted folder. The script requires Python 3.10 or newer. If `py` is unavailable but `python` is installed, replace `py -3` with `python`. Replace the example path with the existing project folder.

~~~powershell
$Project = 'D:\Games\MyProject'
py -3 --version
py -3 .\install.py "$Project" --profile fishing
~~~

This first run previews. Check the displayed destination. For an unrelated game use `--profile general` in every command instead. When there are no conflicts, apply with:

~~~powershell
py -3 .\install.py "$Project" --profile fishing --apply
~~~

If a file differs, the default is to stop before writing. The following option adds only missing files and leaves every existing file untouched. Review any KEEP lines and reconcile the old instructions before using the kit.

~~~powershell
py -3 .\install.py "$Project" --profile fishing --keep-existing --apply
~~~

If `gamekit/PROJECT.md` was kept, manually append the fishing overlay once for the fishing project. The installer cannot merge a protected contract for you. An interrupted install may have created some files. Review the ADDED list, correct the problem and preview again. The installer neither installs clients nor edits their global settings.

## Upgrade from v1

- Back up the old instructions outside the active workspace. Keep your verified mappings, asset registry, exclusions, current task and local edits. Retain authoritative details in the new project and handoff files.
- Compare `payload/AGENTS.md` with the live `AGENTS.md`. Merge unique team instructions and the new routing. If the v1 file was unchanged and you choose to replace it manually, bring over the fish protection first. Verify the active rule still directs agents to `gamekit/PROJECT.md`.
- Map v1 UI, VFX, animation and PBR to `game-ui-ux`, `game-vfx`, `game-animation` and `game-3d-pbr`. Token efficiency and testing become `game-handoff` and `game-qa`. Mobile profiling becomes `game-performance`.
- `roblox-studio-mcp` has the same name in both versions. The installer keeps an existing SKILL.md. Compare it with the English file, retain project-specific details and use one reviewed version. Archive superseded v1 skills outside active skill search paths after checking for custom edits. Avoid duplicate triggers.
- Existing AGENTS.override.md or nearby instructions may change the effective Codex rules. In Antigravity also check GEMINI.md, .agents/rules and active customizations. Never discard team policy. Verify the active client can state the correct exclusions without guessing.

### Prompt for an existing v1 workspace

Give the agent the actual location of the extracted distribution and allow access to it, or supply the two source files for comparison.

> Upgrade only the instruction files in this workspace. First compare the current rules and custom skills against the extracted v2 payload. Preserve every teammate exclusion and local command. For the fishing project, verify that gamekit/PROJECT.md contains the full fish overlay. Merge the new operating rules into AGENTS.md and reconcile the two versions of .agents/skills/roblox-studio-mcp/SKILL.md in English. List obsolete v1 triggers and proposed archive locations. Do not delete files, change source, sync the game or publish. Report unresolved conflicts and show the exact rule that protects fish.

## Discovery check

| Client | Verify | First read-only prompt |
|---|---|---|
| Codex CLI or IDE | Open the project root. Check `/skills` or type `$`. | `$game-handoff Identify the project and protected files. Do not write.` |
| Google Antigravity | Inspect active skills in Customizations or type `/` in a supported client. | `/game-handoff Identify the project and protected files. Do not write.` |

When a selector is missing, open a fresh conversation in the correct workspace and use this fallback:

> Read AGENTS.md, gamekit/PROJECT.md and .agents/skills/game-handoff/SKILL.md in this workspace. State which files actually exist. Identify the target, source and exclusions. Make no changes.

A direct read proves the files are accessible. Verify automatic discovery separately. Do not grant workspace trust to unfamiliar code simply to make a menu appear.

## Roblox Studio connection

1. Save a local test copy. In Studio open the intended place. Go to Assistant, the three-dot menu, Settings and MCP Servers. Older interfaces may show Manage MCP Servers. Enable Studio as MCP server.
2. Expand Quick Connect. Select the installed client you want to use, Codex CLI or Antigravity. The Codex label can read ChatGPT (codex). Repeat for the other client when switching. Keep only one writer. If a client is missing, check installation and current Studio instructions.
3. For Codex CLI inspect `codex mcp list`. For Antigravity inspect its MCP settings and available tools. In either client request a read-only list of Studio sessions. Verify the exact target, tool list and available operations before testing. Recheck after changing clients. A remote session may lack access to the computer running Studio.
4. Only if needed, the optional official Roblox Codex plugin is documented at https://github.com/Roblox/roblox-studio-agent-plugin. Its CLI marketplace command is `codex plugin marketplace add Roblox/roblox-studio-agent-plugin`. Use `/plugins` to select Roblox Studio, then open a new thread. Avoid duplicate server registration. Do not copy Codex configuration into Antigravity.

## Removal

Use the installer output and version control to identify the files it added. Preserve edited notes, project rules and any existing skills. Remove only unchanged kit additions that your team no longer needs. No global uninstaller is needed.
