# ReefTrial • Studio rehearsal

Target Steal A Fish 102237113296729. Studio-only, no deployment or profile writes. [Vietnamese encounter guide](../../docs/StealAFish/tai-lieu/quai-bien.md). Start via F6 or the local pier prompt in a test session. Real characters stay in the original world. Surface and reef are separate scenes in a local ViewportFrame, with server-owned disposable state. No persistent rewards.

| Local source | Studio Edit instance |
|---|---|
| Voyage.luau | ReplicatedStorage.ReefTrial.Voyage |
| ReefView.luau | ReplicatedStorage.ReefTrial.ReefView |
| ReefPilot.client.luau | StarterPlayer.StarterPlayerScripts.ReefPilot |
| ReefTrial.server.luau | ServerScriptService.ReefTrialServer |

The server creates Pilot under ReefTrial only in Studio at runtime. No existing instance was replaced. This folder is outside the old Rojo mapping. Do not sync src over Studio.

Checks completed: Luau CLI compilation and verify.luau, cloned modules in Edit, detached UI and controller flow using mocked services and transport. Reproduce by running `luau verify.luau` from this directory. `python make_check.py` prints the detached integration harness for Studio Edit. It requires the two installed ModuleScripts and uses local controller sources. This is not a real network test.

Next: isolated Play test with disposable data only. Check keyboard and touch capture, interaction with the live HUD, physical pier access at all eight plots, server latency, reconnect and player removal. Normal game scripts may access the main store. Never enable live API access for this rehearsal.

Rollback: disable ReefPilot and ReefTrialServer in Edit. For full removal first compare the four sources with the table above and check for new dependencies. Remove only unchanged trial instances. Remove the folder only when empty. Preserve any teammate edits.
