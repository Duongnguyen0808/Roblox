# Verify your installation and tools

Run from the extracted distribution, outside the game. Python helpers need Python 3.10+ and no packages. Use `python` if `py -3` is unavailable.

~~~powershell
py -3 .\tests\test_kit.py
py -3 .\examples\reward_model.py
py -3 .\tools\frame_report.py .\examples\frames-synthetic.csv --budget-ms 16.67
~~~

Nine automated checks cover preview, repeated installation, preservation of existing files, fishing profile, changed or missing files at handoff, path boundaries, link safety, timing statistics and synthetic reward replay. If Windows disallows link creation, the link test is skipped. Tests create temporary projects. They never launch a game client.

The reward fixture expects 13 tokens after replaying the same fictional event. It cannot validate storage transactions, real purchases or network concurrency.

The synthetic frame file has 20 samples. Expect median 16.50 ms, p95 21.00 ms, maximum 58.00 ms and 10 samples over 16.67 ms. For real captures export a CSV with a `frame_ms` column and one positive finite interval per frame. No interpolation or device inference occurs. The p95 method uses the nearest rank, rounded up. Supply multiple CSV paths to view runs side by side in text. Use comparable sessions with enough frames. This helper cannot capture device data or parse native profiler dumps directly.

### Snapshot drill

In a disposable installation create a text file named sample.txt. From that project root run:

~~~powershell
py -3 .\gamekit\checkpoint.py record -- sample.txt
py -3 .\gamekit\checkpoint.py check
~~~

Edit the sample file. Repeat the check and expect MODIFIED. Exit code 0 means no differences or a successful record. Code 1 means differences and code 2 means an input or file error. Use `record --replace -- sample.txt` only after reviewing the differences. Do not include credentials or private user files. For an actual interrupted task, inspect Git status and the editor too.

### Version 3 validation

- Ran the generator and a separate GLB re-import with Blender 4.3.2 on Linux. See example-output/HarborStall.audit.json. The Windows CMD wrapper was not executed here.
- Compared embedded script sources in the XML place against six source files. A Lua parser accepted the shared Lua syntax. Run texlua tests/market_mock.lua from the distribution root for an optional local test double. This checks fallback, repeat start, restart, cloning and ownership, not Roblox physics, rendering or UI.
- Tested a stock 2.0 upgrade and a repeated install with a changed handoff and custom root rule. The modified files survived.
- Studio acceptance remains open. Follow BAT_DAU.txt and check both modes in a real test place.

### Additional checks including the retained 2.0 skills

- The 13 skill manifests passed the skill validator. A local Codex CLI 0.172.0-alpha.2 discovery probe listed all 13 enabled from a temporary project with no reported discovery errors.
- Nine Python checks passed on Linux. The offline prompt generator's script was exercised with 252 combinations of client, task, style and fishing reminder in a simulated DOM. Clipboard success and fallback branches were simulated. Browser layout and native clipboard permissions were not verified.
- An independent agent resumed a test workspace with stale notes, an already staged UI change, an untracked fixture and a teammate's dirty fish file. It identified the staged work and preserved the other edits. No live editor was involved.
- A separate trial used an extracted copy of the original v1 distribution. The optional keep-existing installation preserved all 19 old files byte for byte. Two instruction files required manual review, AGENTS.md and the Roblox Studio MCP skill. Your project may differ.
- Windows, Antigravity discovery, real Studio sessions, other engines and hardware profiling were not executed here. The direct-read fallback in WINDOWS.md covers clients where the selector is missing. Token savings have not been measured.
