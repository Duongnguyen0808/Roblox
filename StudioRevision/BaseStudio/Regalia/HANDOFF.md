# Base regalia
Steal A Fish 102237113296729. Studio Edit verified against files here. Roll back by comparing and restoring only matching *.before.txt sources in Config.BaseStyles, Modules.HouseManager and UI.HouseShop, then removing the new Config.HouseRegalia. No changes to MainServer, economy, lab, boats or cloud data.

| State | Action | Outcome |
| --- | --- | --- |
| Eligible at post | Buy or equip | Commit once, start save, broadcast glow and defer appearance 1.35s |
| Changing | Repeated purchase | Ignore, retain current state |
| Changing | Release | Invalidate token, no delayed application on new owner |
| Palace equipped | Character spawn | Add removable mantle, shoulder plates and crown |
| Palace equipped | E at throne | Check live owner, range and occupancy then sit |
| Other appearance | Switch or leave | Remove wardrobe, court, guards and prompt |

Creator Store references: Knight statue 116175431, Royal Lion Throne 93276497804592, King's Crown 14555909006. Only geometry and crown texture IDs used. Serpent and outfit trim original native parts.

RegaliaQA.rbxlx is a local fixture with transient cash and no live saves. In Play, press E and buy tier 2. Run FiveFloors.spec.luau on QA Server, then Buy.spec.luau on Client. Run Sit.spec.luau on Server then press E. Verified duplicate guard, actual glow before swap, $85,382,330 remaining, restored camera, fifth floor seat, respawn dress, cleanup on equip. Geometry.spec.luau on detached production deck clones passed 200 combinations, peak 428 decoration instances per tested top deck. No physical mobile, simultaneous eight-player performance, live storage or full game purchase test. Screenshots Rong.jpg, NgaiVang.jpg and TinhVan5.jpg from isolated Play.