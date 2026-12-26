# House upgrades | Steal A Fish 102237113296729
Studio Edit is authoritative. No publish. Shared MainServer changed again for boats after installation. MainServer.server.luau and MainServer.before.txt are historical snapshots only. Do not replace the current script. Merge or reverse only the hunks in MainServer.patch against the current source.

| State | Request | Guard | Result |
|---|---|---|---|
| Owner near post | E / State | Alive within prompt distance plus 0.5 server tolerance | Quote from current profile |
| Owned tier t | Buy t + 1 | Same tier and look, enough cash, no pending save | Deduct once, equip, persist HouseTier and HouseLook |
| Owned look | Equip | Unlocked and different | Free change, protection retained |
| Pending | Buy or Equip | Prior save unconfirmed | Block and retry after 2, 4, 8 and 16 seconds, notify on exhaustion, retry on next interaction |
| Release | Disconnect | Existing assignment | Clear appearance and shield state, discard pending owner callbacks |

Prices from decoration milestones in docs/StealAFish/06-can-cu.md. Per tier +4s to next shield activation, -1s to next cooldown. Rebirth still grants its original bonus. Deck paint leaves slots and collisions intact. Art/lagoon.png generated with built-in imagegen using prompt.txt, uploaded as 139363576771505.

## Validation
Geometry.spec.luau in real Studio Edit returned 200 combinations on detached floor copies. All 8 post locations over Meadow. Actual Play observed 8 stations, 1 enabled for the local owner, GUI and remote installed. No live purchases. HouseQA.rbxlx is a local standalone test place with temporary profile, single copied facade, no real datastore or boat. Run Play.spec.luau once in fresh QA Client near post and Server.spec.luau in QA Server command context with separate mock cache. Verified E, buttons, correct $85,382,330 remaining from $1B, replay, sequence, equip, ownership, range, insufficient funds, save retry, reset and reattach. Inspected corrected roof, tank lighting and UI. No physical mobile, multiplayer, live persistence or timed full shield test.

## Scoped rollback
Reverse only MainServer.patch after checking newer edits. Remove only installed HouseShop in StarterPlayerScripts.UI, HouseManager in ServerScriptService.Modules, BaseStyles in ReplicatedStorage.Modules.Config, HousePreview in ReplicatedStorage and HouseStation with BaseStudioV1 under each base. Preserve all user data and boat changes. BuildPosts.luau and Preview.luau are Edit-only installers, not startup scripts.
