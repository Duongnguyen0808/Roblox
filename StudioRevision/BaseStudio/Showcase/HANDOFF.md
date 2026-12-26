# Showcase revision
Steal A Fish 102237113296729 Edit. Changed only ReplicatedStorage.Modules.Config.BaseStyles, StarterPlayer.StarterPlayerScripts.UI.HouseShop and new ReplicatedStorage.HouseUpperPreview. The latter is a geometry-only snapshot of Floor_1 used to simulate floors 2-5. UpperPreview.luau is its Edit installer. Restore matching before.txt sources after checking for other edits, then remove HouseUpperPreview to roll back. Preserve boat code and MainServer. No publish.

| Input | Guard | Outcome |
| --- | --- | --- |
| Open at station | Existing ownership and distance checks | Start preview at unlocked height |
| Preview or drag | Shop open | Local-only height cycle 1-5 or orbit camera |
| Buy or equip | Existing HouseManager validation | Appearance applied to owned floors, top alone receives skyline |
| Release | Existing owner release | Restore original colors and remove trim |

Creator Store geometry 9558231982, crystal mesh 9558210475. No third-party scripts. Built-in imagegen background in Art/aurora.png, exact prompt in Art/prompt.txt. Roblox 118512778445110.
Use ShowcaseQA.rbxlx for the final local test fixture. HouseQA.rbxlx was an intermediate local test. Play.spec.luau in ../ tests purchases on a fresh QA client. Verified E, drag, all five upgrade previews, animated moon, five stories, and stub purchases/re-equip ($85,382,330). Geometry.spec.luau returned 200 cases and peak 217 trim descendants per tested roof deck on clones in the production Edit model. No physical mobile, multiplayer load, live persistence, production purchase or timed Rebirth test. Captures DeCung.jpg and TinhVan.jpg from isolated QA.