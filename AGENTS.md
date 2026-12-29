# For contributors and their coding agents

Everything needed to work on this project, with no earlier context. Players read [README.md](README.md) and [docs/players.md](docs/players.md).

Last updated: 2026-12-29, version 0.19.0. **Seen in the game on one Mac: setup accepts the options, games start on Pangaea and Border War with Better Balanced Maps and Ready-made Tiles off, and supply, the Commander, Builder forts, technologies and the looks of the new units work. On 2026-12-29 the owner said of version 0.17.3 that "everything seems to be working ok", without going through the rules one by one. Not seen yet: Rivals since its last fix, any online game, and a game with Better Balanced Maps on.** [What only the game can settle](#what-only-the-game-can-settle) lists the rest. Say so plainly wherever it matters, and never call a rule tested because its files parse.

## Design intent

The owner's direction. When a change pulls against one of these, raise it before building.

- **One big simple rule over many small ones.** The headline is **supply**: outside its own land an army needs a Supply Column, a boat or a held fort close by. Supplied it fights at +3, cut off at -10 and without healing. A new rule must serve the headline, or be something a player can ignore. When in doubt, cut.
- **Three lines say it all to a player:** supply your armies, connect your cities, raid theirs. Texts lead with them.
- **Strategy and logistics come first.** Wars should be won by planning, supply, routes and terrain. Massing troops must not solve a logistics problem.
- **Constant skirmishing.** Players should probe, raid, scout for new ways in and set up forward bases from early on. Raids pay without taking a city, forts far from home are easy, and damage repairs quickly so that no single raid decides the game.
- **Distance pays, and distance is exposed.** A route between a player's own cities earns more the longer it is, from either end, and gives the rival more to raid.
- **No gameplay scripts.** Rules work through the game's data alone, for stable online play. If an idea needs a script, find a version in data or ask the owner.
- **Every strong option has a cost and a counter.** Give an honest opinion and tune the numbers before building.
- **Two human rivals and about three computer players.** Nothing helps the player who is behind, and there are no religion mechanics.
- **Maps are built for military competition.** A new world each game, a rich center, flanking routes, useful water and a solid capital. Prefer subtle terrain to obstruction.
- **One package, heading for one switch.** As few menu options as possible, one install line, no Steam Workshop.
- **Reuse the game's art by reference.** Never commit the game's files.

## Requirements

- **Target Gathering Storm, on Steam for macOS.** Both players own Rise and Fall and Gathering Storm. Ownership of any other DLC is unconfirmed, so flag anything that needs it.
- **Keep both players identical.** Both must have the same mod files and versions.
- **Don't damage a player's setup.** Tools must not delete or overwrite mods, saves or settings that this package did not create.
- **The repository is public.** Don't commit secrets, personal data, saves, logs, or files from the game or its DLC, including its databases.
- **Don't add another author's files without a license that allows it.** A mod without one may only be downloaded from its author's own repository through `mods.list`.
- **Don't edit the outside mods.** Our changes go in separate mods that load after them. The Better Balanced Maps notice asks for permission before a modified version is widely distributed.

## Files

| Path | Contents |
| --- | --- |
| `README.md` | What the package is and how to install it |
| `docs/players.md` | For the players: first games, every rule, help and credits |
| `docs/game-guide.html` | The same rules as one interactive page, in one self-contained file |
| `docs/future.md` | Ideation only. Nothing in it is due for implementation |
| `mods/` | Our own mods, one folder each. The installer gives every one of them to players |
| `mods.list` | The outside mods, each pinned to a commit and a fingerprint |
| `workshop.list` | Mods that players must fetch from Steam. Empty, and it should stay empty |
| `install.sh`, `VERSION` | The installer, for the bash 3.2 that macOS includes, and the package version |
| `tests/run.sh`, `tests/check_mods.py` | Installer tests in throwaway folders, and checks of our mods without the game |
| `images/`, `licenses/` | Pictures for the docs, and the license files of what we install or include |

Our mods in `mods/`. Until version 0.18.0 the folder was `drafts/`, and `WarfareEconomy` was `WarfareEconomyDraft`:

| Mod | What it does |
| --- | --- |
| `WarfareEconomy` | Supply and the rules around it, one data file each, behind four options |
| `Rivals1v1` | The Rivals map type, version 0.8 |
| `SharperAI` | Six groups of changes to the computer players, each with an option, version 0.6 |
| `TwoPlayerPreset` | Lobby defaults for two rivals |
| `PolicyCardValues` | Interface only. Shows a policy card's worth on hover, using Better Report Screen's calculation |
| `BorderWar` | The test map: small and fixed, for trying the war rules quickly |

## Working rules

- Take the first open item under [Next steps](#next-steps) that no pull request covers.
- Work on a branch, one purpose per pull request, and don't push to `main`. **The installer downloads `main`, so every merge reaches players.**
- Say in the pull request what changes in the game and what you tested. Wait for its two checks, `Installer tests` and `Mod checks`.
- When a rule or number changes, update `docs/players.md` and `docs/game-guide.html` together, and the README when a feature is added. Record decisions here and ideas for later in `docs/future.md`. Keep the docs to these files.
- When mod files change, raise the mod's `version` and the package's `VERSION`. Never change a mod's `id`. The installer removes a mod's old folder when you rename it, but the game may then treat the mod as new and switched off.
- **Test content stays in Border War.** Texts, test lines and lobby options that exist only for testing don't belong in the other mods.
- Run `python3 tests/check_mods.py` after changing a mod, and `tests/run.sh --real` after changing the installer or before publishing.
- Leave `.gitattributes` alone and use plain ASCII file names in mods, because both affect the match code.

**To move an outside mod to a new version,** change its commit in `mods.list` and compute the new fingerprint, on a Mac, from a folder holding only the unpacked mod, named as in `mods.list`:

```
LC_ALL=C; export LC_ALL; find FOLDER -type f ! -name .DS_Store ! -name '._*' -print0 | xargs -0 shasum -a 256 | sort -k2 | shasum -a 256
```

## Next steps

| Order | Step | Needs the game |
| --- | --- | --- |
| 1 | See whether Better Balanced Game has released its barbarian fix ([pull request 690](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690)). If so, propose the new version | No |
| 2 | Write a test that runs the Rivals script against a stand-in for the game's map functions, with made-up terrain rules, and measures the [fairness limits](#the-rivals-map) | No |
| 3 | Start a single-player game on Rivals, then one on Pangaea with [Better Balanced Maps](#better-balanced-maps) on | One player |
| 4 | [Solo check](docs/players.md#1-try-it-alone) of the rules not seen yet, on Border War | One player |
| 5 | [First online game](docs/players.md#2-your-first-online-game), then [the second](docs/players.md#3-your-second-online-game): 20 turns, a save, a reload and a rejoin with no desync | Two players |
| 6 | Merge the mods and options into one switch, and call it version 1.0.0 | Two players |

If step 3, 4 or 5 fails, fix that before anything else.

**Open questions for the owner:**

- Do airlift and radar stay? They are on trial.
- Do both players own New Frontier Pass or other DLC? Better Balanced Game says it needs only the two expansions, but an earlier release failed without all DLC.
- What license should our own work have?

**Cut on 2026-12-28 and 29, because there were too many small rules and no big simple one.** Don't bring them back without asking:

| Cut | Why |
| --- | --- |
| Farms feeding armies | Farms ring most cities, so a besieger was never short of food |
| Distant mines sending ore only by caravan | Hard to explain and to see, and it rested on an unproven effect. Distance pay does the same job in one line |
| 15% less production outside the capital | A punishment for having cities. Routes now only reward |
| Pontoon bridges | A small extra with no model. Boats matter through supply instead |
| Cheap Spearmen | Two of them stopped an attack that cost 1.5 times as much |
| One more charge for Builders | The owner's call after the first games. Repairs never use a charge, so recovery from raids stays fast |
| The Supply Column's population cost | The column is now needed for every invasion, and losing it is cost enough |
| Half supply: -5 next to tanks, the Varu and the Domrey, and 2 extra from the Commander for cut-off units | A unit is supplied or cut off. One less thing to work out |
| The people of a captured city wearing down its garrison | Hard to follow, and it rested on an unproven effect. Supply alone now decides who holds the city |

**Parked or dropped:** rams and siege towers built in woods (in the history before version 0.10.0), medics sharing their unit's damage (needs a script), winning by taking the rival's capital, two combat units per tile (needs scripts, high desync risk), radar markers and naval blockades (need scripts), Extended Policy Cards (Steam only, no license), and our crest on the main menu (needs a changed copy of the game's menu layout, which a game update could break). Later ideas: City Lights (Steam 2190389813, no license found, test it alone first), and a faster finish through Better Balanced Game's own victory settings.

## How the rules work

Numbers for players are in `docs/players.md`. This is what the files don't tell you.

### Warfare and economy

- **Options:** `CIVVI_WE_LOGISTICS`, `_COMBAT`, `_TRADE` and `_LATE_GAME` decide which files load. To take out one rule, delete its `UpdateDatabase` block in the `.modinfo`. The medics have two blocks.
- **Supply** (`Data/Supply.sql`): every human land unit carries Needs Supply from the Classical Era on, wherever it stands: -10 strength outside its own land and no free healing in neutral or enemy land. Supplied comes from a source close by, gives the healing back and gives +13. **The fight preview therefore shows -10 and +13 together for a supplied unit, +3 in all.** The owner saw both lines in a new game on 2026-12-29, version 0.17.2, when Supplied gave +10. In that version a Swordsman at home also got the -10 for attacking a unit just outside, which the owner called bad. So since 0.17.3 the -10, and everything that cancels it, needs both the unit and its target to be away: outside its own land, or in enemy land for light cavalry. Healing goes by the tile the unit stands on. It covers human players only, so that computer invasions don't weaken. In rough simulations of a walled Classical city, with an attacker spending 1.5 times the defender, the city fell in about 8 turns with a column and never without one. At -5 it still fell without one, in 12 turns, which is why the number is -10.
- **Why Supplied gives +13** (since 0.19.0, was +10): the owner asked for a fair advantage for the attacker that can be countered, and approved this one. The counter is the Supply Column: without it the invader drops by 13. In simulations of a walled city, with Militia in forts or without, equal spending never took it at +0 to +5. At +3 it takes about 1.4 to 1.8 times the defender's spending up to the Industrial Era and 2 in the Modern, a little less than in plain Better Balanced Game. In an open battle on the defender's land, an invader who spends the same wins 0 to 21% at +0, 35 to 68% at +3 and 51 to 98% at +5. So +3 is an even fight, and +5 would make attacking better than defending. Losing the column on turn 2 turns an even fight into a sure defeat. Computer players get neither the -10 nor the +13.
- **How the -10 came to work.** The first version handed the -10 out by whose land the unit stood on. In a new game nearly every unit had it, at home too. Now every unit carries it, and the bonus itself asks where the fight is. That works since version 0.17.2, seen in a new game. Two versions in between looked broken, with four conditions on the -10 and then with `Permanent` 0 on the ability. Those results probably came from a game saved before the update, so they prove nothing about either (see [Testing](#testing)). **The price: allied land, a suzerain's land and the sea need supply too.** Light cavalry has its own copy of the two abilities (`..._RIDERS`), because it asks for enemy land instead of not its own. A unit is in `CLASS_CIVVI_NEEDS_SUPPLY` or in `CLASS_CIVVI_HORSES`, never both. Every source hands out both versions.
- **Names:** the Supply Column was called Supply Wagon before version 0.13.0, and its ids still say `SUPPLY_WAGON`. The game's own Supply Convoy, the Medic's upgrade, is renamed Field Hospital so that nobody mixes them up. English only.
- **Unit pictures** are the game's own, linked by name in the `Icons.xml` files. The game asks for the unit panel's picture by civilization, so each unit needs one link per group of civilizations.
- **Prices of the Supply Column and the Militia** rise with the game, so that an average city needs about 2 to 3 turns for one in every era. The owner asked for that: a column should be easy to train, a Militia no longer done in 1 turn. We took an average city as one that trains its era's infantry in 5 to 6 turns. A spare column adds about 5% to the cost of an invasion, and it saves the army once. That is worth it in the late game and about even in the Classical Era. Raiders still gain: they capture the column, and one stroke takes 13 from every unit it fed until the spare comes up.
- **Captured cities:** a supplied garrison holds the city, one without supply doesn't. It gives 30 loyalty a turn while the city is occupied, 8 of it from the game and 22 from us, against at most 20 from nearby citizens. Every garrison gets our 22 through the player's trait, a way the game uses itself. From the Classical Era the unit in the city center takes them away again, and Supplied gives them back. **No ability in the game changes a city like that, so it is unproven. If it does nothing, every garrison holds,** which is no disaster. Until 0.18.0 the people wore the garrison down instead, 20 health a turn. The owner agreed to drop that.
- **World Congress** (`Data/Congress.sql`): the owner wants it gone. It uses the switch of the game's own scenarios, plus a start era that never comes. Emergencies, aid requests and scored competitions go with it. Diplomatic Favor stays and can be traded.
- **Spies** (`Data/Spies.sql`): a mission succeeds when three dice reach a target, and each level lowers that target by 2 instead of 1. A new spy keeps the usual odds. A major player's capital counts as 2 levels harder, which doubles too. Gain Sources gives 1 level, worth the same as the old 2. The later spy slots keep their dates, so everyone can have one more spy.
- **City-state armies** (`Data/Levy.sql`): hiring costs 12% of the units' purchase price instead of 25%. Discounts from leaders and policies still apply on top.
- **Sight** (`Data/Sight.sql`): the owner's numbers are 1 for early foot soldiers, 2 for archers and cavalry, 3 for Scouts. The +1 sight for recon units is off Better Balanced Game's Discipline card, at the owner's suggestion, because it would make 4. It takes 1 tile away instead of setting 1, so unique units with better eyes keep their lead. Catapults and archers keep 2, or they would need a spotter to shoot. It loads after everything else.
- **Hiding in the trees** (`Data/Ambush.sql`) joins two things the game does separately: submarines hide this way, and Vietnam's units get a bonus in the same places. **Nobody has run the combination.** It replaced the idea of an Ambusher unit. Hiding only fortified units was the owner's first wish, but no check for that works without a script. It covers computer players, so nothing changes when one takes a seat. To remove only this rule, delete its `WE_Ambush_Data` block.
- **Light cavalry** needs supply in enemy land and not in neutral land, and earns culture but no science for kills. Both are the owner's choice, because it already has speed, sight and double plunder. In an ally's land it needs none.
- **Raid rewards** count only between human players, so nobody farms the computer players. The size of a pillaging payout belongs to the raider and can't depend on the victim, so it stays the same for everyone.
- **Militia** (`Data/Militia.sql`): the owner chose that the citizen never returns to the city, and that it can build and repair in exchange. Also the owner's: a bonus at home and a penalty everywhere else instead of a bonus against light cavalry. It is +5 at home, because with 7 or 10 Militia in forts defend a city better than real infantry for less production. It is -10 abroad, up from -5 after the first play test, and a cut-off Militia is at -20. An ally's land counts as abroad. It stops small raids and nothing bigger. In simulations 3 Horsemen in a city's land for 5 turns, with the army away, pillage 9 of 9 tiles. One Militia standing there saves 3, two save 4, three save 6. One ordered when the raiders are already in sight saves about 1, so guards must be planned. A citizen each, a real price, no zone of control and no corps keep a crowd from paying off. It has no `UnitAiInfos` on purpose, because computer players would trade growth for units they use badly. **The block takes the pillage order away from a unit, a switch that no mod we found has used on pillaging.**
- **Corps and armies:** a merged unit has one health bar, so +11 and +17 are where it breaks even with two and three single units in simulations. Shaka and Spain get the same date as everyone and lose their head start.
- **Forts can't touch each other,** so they never wall off the middle, and they give no yields, so they never replace a farm.
- **Forts supply through the unit standing on them,** because data can see that a fort is near but not whose it is.
- **Medics** stay support units, so they share a tile with a combat unit and a Supply Column. `UnitCaptures` lists them as capturable. Nobody we found has tried that on a support unit, and the game's normal rule destroys them. If early invasions feel too easy, cut the Battlefield Medicine card first.
- **War Caravans** use the game's own pay by the tile, as in Hunza's gold. Its modifier type exists only with the Gran Colombia and Maya pack, so ours has a name of its own. The effect counts foreign routes too, so their production is set to zero.
- **Fort combat:** the game has no test for an enemy standing in a fort, so those bonuses sit on the defender and count only while it defends on one.
- **Commander:** copies the stats of its era's light cavalry through technology checks. It costs more than the cavalry of its era, because it needs no horses, oil or upgrades, and supply only in enemy land. Any cheaper, an army of Commanders would be the best buy. It turns barbarians with the button Qin the Unifier's units have, no religion involved. It carries 2 charges, because a unit is removed when its last charge is spent, so the first use is free. The game's other way, capturing a unit by beating it (Eagle Warriors, Mongolia), leaves barbarians out, and data can't change that. Its +3 is the same with or without supply. Whether a Great General already helps a unit is asked when the bonus is handed out, not in the fight.
- **Anti-cavalry** (`Data/Cavalry.sql`): +14 against cavalry instead of +10, because the owner wanted horses countered 10 to 20% harder. That is 17% more damage dealt and 15% less taken. In simulations a Classical home army that is one quarter spears beat an all-horse army of the same price 6 times in 10 before, and 9 in 10 now. Armies of nothing but spears still lose to swords and archers.
- **Unique units** (`Data/UniqueUnits.sql`) follow the unit they replace, the owner's rule. Most rules pick units by type and reached them already. Checked against every civilization, only two missed something: Egypt's chariot, and the Panzer that Better Balanced Game gives Barbarossa when the Moar Units mods are present, which we don't install. The file loads last and copies our classes (`CLASS_CIVVI_...`) from the replaced unit, both ways, so a rule that names a single unit must hand out such a class to reach its unique versions. Units that replace nothing, such as the War-Cart and Mountie, follow their own type. Two exceptions are the owner's picks, in `Data/UniqueSupply.sql`: the Keshig and Saka Horse Archer need supply in enemy land only, and the Viking Longship supplies 3 tiles. The Varu and Domrey gave half supply until the owner cut half supply altogether. The Longship is the one to watch, because it can stand in for a Supply Column along a coast. Offered and not picked: the Ngao Mbeba hiding in its own land, and the Malon Raider pillaging for 1 movement. Warrior Monks and Nihang count as infantry. The War-Cart keeps the game's immunity to the anti-cavalry bonus.
- **Barbarian technology:** the share is 100% because a lower one may round down to one player in a two-player game, which changes nothing.
- **Fixed by the game:** trader speed, health from plundering a caravan, pillaging a tile twice.
- **Computer players** skip supply and get everything else. They won't plan around forts or airlifts.

### The Rivals map

- Built for Small: two humans, three computer players, nine city-states. Standard works too. Duel and Tiny often miss the limits.
- Every sort breaks ties, and all randomness comes from the game's own generator, so both computers build the same map. Keep it that way.
- Strategic deposits per 100 land tiles rise from 2.3 at home to 4.7 at 17 or more tiles, and 6.8 around the passes.
- Four inland rivers, two per human, are mostly 1 tile wide and end in a small lake. They run beside the armies' path and never cut it.
- Finding a fair map took about 5 seconds on average and 37 at worst outside the game. Of 120 Small maps, one missed a limit by a hair, and none was broken.
- One computer player shares the humans' landmass, within one tile of equally far from both, as a buffer state that either can win as an ally.
- A map outside these limits is rolled again, up to 250 times:

| Compared between the two humans | Limit |
| --- | --- |
| Land types around the capital, early luxuries and strategic resources | Identical mix |
| Land closer to you than to your rival | 5%, and 6% weighted by quality |
| Hills on that land | 15% |
| Room for cities | 2 cities |
| Walk to the shared computer player and to the front | 1 tile |
| Walk to each pass | 2 tiles |
| Walk to each inland river, and its length | 3 tiles, and 3 or 4 |
| Room to march, for both | At least 4 units abreast to the open pass, 2 to the shore pass |
| Distance to a waterway, usable water, a narrow crossing | 1, 2 and 3 tiles |

### Sharper AI

- Data only, with no resource bonuses. The lobby's difficulty setting makes the computer players stronger: humans on Prince, computer players on Immortal.
- **Nuclear weapons:** Build Only is the default, because "only after being nuked" needs a script. Retaliation is unproven, and it does nothing while the World Congress is off, because it waits for a Nuclear Emergency.
- **Diplomacy:** the random first impression and the difficulty penalty are removed. Friendship needs an opinion of 5, an alliance 15 and Civil Service.
- **Opportunism:** a target's score falls with the strength of the units within 3 tiles. Both the base score and that penalty are raised by 40%.
- Run only one AI mod at a time. Real Strategy is the alternative to compare against.

### Two Player Preset

- **The setup error is settled as far as it can be without the game.** On 2026-12-28 the owner reported that this mod too made the setup screen call an option invalid. The cause was the quoted numbers in the other two mods: once those were fixed, setup accepted the options with this one on. On 2026-12-29 we ran the setup files of the game, Better Balanced Game, Better Balanced Maps and all our mods together outside the game: every default this mod sets is one of the choices its option offers, with the same type. Nobody has tried it since.
- Keep it off on Border War, because it sets up five players and that map takes two.
- It sets a 250 turn limit, because Better Balanced Game's Custom victory setting would make it 500. Diplomatic victory is off and must stay off: without the World Congress nobody can reach it.

### Better Balanced Maps

- Its `.modinfo` tells the game to run `Data/BBS_D.lua`, a file that isn't there. **The author deleted it on 2024-04-15 and left the line in, so every version tagged since then, 0.9 to 1.40.1, has the same gap.** No other version fixes it, and we don't edit outside mods.
- We found no report of it stopping a game, and it didn't cause the startup error on Border War, which stayed with this mod off. So it is probably harmless, but nobody has started a game with it and our mods together since the real cause was fixed.
- Rivals and Border War don't need it, so the player guide says to leave it off. If a Pangaea game with it on gives the startup error, take it out of `mods.list`, which also saves 173 MB of download.

## How Civ VI mods work

We know of no complete official reference. These facts come from the data of game version 1.0.12.54 on a Mac, and from modders' reports.

- **Mods folder on macOS:** `~/Library/Application Support/Sid Meier's Civilization VI/Sid Meier's Civilization VI/Mods`, with the name twice. Many guides show it once. The game was writing beside the inner one, so the installer prefers it when it exists. On 2026-12-28 our mods loaded from the inner one.
- **Logs and caches:** in `~/Library/Application Support/Sid Meier's Civilization VI/Firaxis Games/Sid Meier's Civilization VI/`. `Logs/Modding.log` and `Logs/Database.log` show load and SQL errors, `Logs/Lua.log` would hold script output, but the game on an ARM Mac did not write it on 2026-12-28. `Cache/DebugGameplay.sqlite` and `Cache/DebugConfiguration.sqlite` hold the last game's rules and the lobby.
- **`.modinfo`:** `FrontEndActions` run for the menus and setup, `InGameActions` when a game loads. List every file under `Files`, with the same upper and lower case. `version` is a whole number. Lower `LoadOrder` loads earlier. Start from one of ours.
- **Criteria:** `RuleSetInUse` with `RULESET_EXPANSION_2` means Gathering Storm rules. `ConfigurationValueMatches` reads a lobby option. The Gathering Storm mod id is `4873eb62-8ccc-4574-b784-dda455e74e68`.
- **Numbers in lobby options must be unquoted** in SQL: `1`, never `'1'`. The columns have no type, so a quoted number stays text. On 2026-12-28 no game could be created while Sharper AI or Warfare and Economy was on, and both quoted theirs. With the quotes gone, setup accepted both, and the log of the next game shows their options stored as whole numbers. Our reading is that the game stores the value as a number and then finds no matching choice. The check catches this.
- **Never place an improvement without an owner from a map script,** other than tribal villages. On 2026-12-28 Border War crashed twice while loading, both times at the same place in `GameCore_XP2`, reading address 0xe0. Both look like the game creating a unit: first a barbarian at a camp our script placed (tile 364), then the first unit at the west capital (tile 544). Farms, mines, forts and the camp all had owner -1. With Ready-made Tiles off, the same setup loads. Our reading is that a new unit looks around and the game asks for the owner of what it sees. The option is now off by default, and its tiles belong to the player on their side, which nobody has loaded yet. The camps are gone, because the game places its own.
- **"One or more of the startup scripts has an error"** came up on Border War on 2026-12-28, after the camps were gone, and again with Better Balanced Maps off. A game on Pangaea started with the same mods, while Rivals gave the same message. Cause: both our map scripts asked `PlayerConfigurations[id]:IsHuman()`, which works in the menus and which we found in no other map script. They now survive if it is missing, and Border War's script then ran to the end. Better Balanced Maps was a suspect too, see [below](#better-balanced-maps). The Mac game writes no `Lua.log`.
- **New units** need art links, or they show as Warriors, and `UnitAiInfos` tags, or the computer players ignore them.
- **Put "whose land is it" on the bonus, not on the grant of an ability.** The game's own examples (Digger, Cossack, Vietnam, the Fascism legacy) all do that. We granted one by territory until version 0.16.1, and nearly every unit had it, at home too. In combat, two modders found that `REQUIREMENT_UNIT_IN_OWNER_TERRITORY` looks at the tile being attacked ([test](https://forums.civfanatics.com/threads/solved-custom-requirement-does-not-trigger.641173), [bug report](https://forums.civfanatics.com/threads/1-0-0-341-owner-territory-bug-cossack-e-g.649739)). The owner saw the same on 2026-12-29: a Swordsman at home got the -10 for attacking just outside. **To ask about the unit's own tile, put the condition in `OwnerRequirementSetId`; in `SubjectRequirementSetId` it asks about the tile under attack.** Better Balanced Game cured the Cossack of this fault by moving its condition there (`Russia.sql`, "corner case where Cossacks don't work on borders"). `REQUIREMENT_UNIT_ADJACENT_TO_OWNER_TERRITORY` as a second condition on the subject doesn't help: the bug report describes the Cossack, which had exactly that, without its bonus in this position. We ask in both places. Whether the owner's answer follows a unit as it walks is not yet seen in our game.
- **An ability that is handed out (`Inactive` 1) has `Permanent` 1, the default.** All 19 handed-out abilities with a condition on their strength, in the game and in Better Balanced Game, have it, and so do ours that work in the game. Only the Great General's and Great Admiral's have 0. It doesn't make an ability stick: the Tagma's and the Comandante General's auras hand out such abilities by distance. An ability sticks when the modifier that hands it out has `Permanent` 1. Whether 0 does harm is unknown, because our test of it was probably an old save. `tests/check_mods.py` catches a 0, except on two of the Commander's abilities, its +3 and Convert Barbarians, which the owner saw working that way.
- **Before you put a condition on a strength bonus, find the same condition on one in the list below, in the game's files or in a mod that works.** We suspect that a condition the game can't answer in a fight switches the bonus off without an error. **Seen working in our own game:**
  - `REQUIREMENT_UNIT_IN_OWNER_TERRITORY`, both ways, and `REQUIREMENT_UNIT_IN_ENEMY_TERRITORY`.
  - Two conditions at once: not own land, with either `REQUIREMENT_PLOT_ADJACENT_FRIENDLY_TERRITORY` or `REQUIREMENT_UNIT_HAS_ABILITY`, both with `Inverse`. We saw these bonuses appear. Whether they go away when they should is not confirmed.
  - Human and era checks as the bonus's `OwnerRequirementSetId`, on a built-in ability.
  - A bonus on the leader's trait without any ability, `MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH`.
  - An ability handed out by distance from a unit, with or without a condition on its bonus.
- **In use by the game or Better Balanced Game:** opponent tests, attacking or defending, `REQUIREMENT_PLOT_ADJACENT_TO_OWNER`, terrain and improvement of the tile. **No example on strength:** `REQUIREMENT_UNIT_EMBARKED`, `REQUIREMENT_UNIT_TAG_MATCHES`, `REQUIREMENT_PLAYER_HAS_TECHNOLOGY`. The last one sets how strong Commander and Militia are, so check that in the game.
- **A unit with build charges shows one figure per charge left,** as Builders do. The Militia has one charge, so on 2026-12-28 it stood there as a single man at full health. `DoNotDisplayCharges` set to `true` in its `Units.artdef` entries turns that off. The game's own Legion does the same.
- Two mods that replace the same screen conflict.

**Avoiding desyncs,** when the two computers disagree about the game:

- Prefer data to Lua. Never let random or machine-dependent values, the clock, the local player or interface state decide anything in gameplay.
- In gameplay Lua, use `Game.GetRandNum`. Don't use `math.random`, or `TerrainBuilder.GetRandomNumber` during play. The desync in Better Balanced Game 7.5.1's default barbarian setting is blamed on the second.
- Don't rely on the order of `pairs()`. Sort first, and break ties.
- Rules that check who is human are the likeliest to fail when a player drops and the computer takes the seat.

## Testing

**Without the game.** `python3 tests/check_mods.py` checks that files parse, exist and are listed. To run the SQL too, add `--gameplay PATH/DebugGameplay.sqlite --config PATH/DebugConfiguration.sqlite`, taken from a computer that has run a Gathering Storm game without the mod. That also checks that every unique unit has the same classes of ours as the unit it replaces. The files are opened read-only. Never commit them. Our checks so far used a Rise and Fall database, where the tables `Resource_Consumption` and `Units_XP2` and the type `EFFECT_CHANGE_UNIT_OPERATION_AVAILABILITY` are missing and need stand-ins.

**Always test an update in a new game.** On 2026-12-29 the owner tried version 0.17.2 in an older save: the -10 and all eight test lines we had added were missing. In a new game the -10, the +10 and seven of the eight lines showed, and nobody had tried the eighth. Our reading is that the game attaches abilities and bonuses when a game or a unit is created and the save keeps them, while texts and numbers come from the new files. So an old save looks updated and isn't. **Before you trust a result, ask whether it was a new game.**

**A change that isn't on `main` yet:** run `./install.sh --source .` in your copy of the repository.

### What only the game can settle

| Area | Check | If it fails |
| --- | --- | --- |
| Options | Four appear, and turning one off removes its rules | |
| New units | The Commander looks like Horsemen, the Supply Column like a Trader, icons at every size | Look for `WarfareEconomy.dep` in `Modding.log` |
| Unit pictures | In the unit panel: a loaded camel for the Supply Column, an officer on horseback for the Commander, a worker with a sledgehammer for the Militia. They change with the civilization, never with the era | |
| Field Hospital | The Medic's upgrade has this name in the production list, upgrade button, technology tree and Civilopedia | |
| Supply | -10 everywhere outside its own land, nothing at home, and nothing when it attacks across the border from home, although every land unit lists Needs Supply (-10 abroad). No healing in unowned and enemy land. Scouts, aircraft and boats don't list it. Next to a column the preview shows -10 and +13 | The -10 and Supplied work, seen on 2026-12-29 when it gave +10. No -10 anywhere in a new game, or one that comes and goes at the wrong place: the condition in `OwnerRequirementSetId` doesn't follow the unit. Set it back to NULL on the strength bonuses in `Supply.sql` and `Militia.sql`, which restores version 0.17.2. If +13 never shows, Supplied isn't handed out: see the note at the top of `Data/Supply.sql` |
| **Light cavalry supply, early** | At war, a Horseman in unowned land fights without the -10 and heals. In enemy land it gets -10 and no healing, and a column within 3 tiles gives +13 and the healing. A Swordsman needs supply in both | The game does answer `REQUIREMENT_UNIT_IN_ENEMY_TERRITORY` in a fight, seen on 2026-12-29, so look at the riders' classes and abilities first |
| **Hiding in the trees, early** | Two humans: a Swordsman in unowned woods is invisible to an archer 2 tiles away with a clear view, and appears when a unit steps next to it. Visible outside the woods, and in woods in its own land. Still right after a save, reload and rejoin | Never hides: take `CIVVI_TREES_NOT_OWN_LAND` out of both sets, and the trees hide at home too. Hides everywhere: take the rule out |
| Who spots hidden units | A Scout, Skirmisher and Ranger from 2 or 3 tiles. Note whether cities, Militia or Builders do, whether a city can shoot it, and whether an attack reveals it for a turn | |
| Walking into hidden units | The order stops next to it. Note if the unit attacks by itself, and whether computer armies act oddly | |
| Sight | A Warrior uncovers 1 tile around it, an archer 2, a Scout 3, a Warrior in a fort 2. A Musketman sees 2 | Exploring is too slow: in `Data/Sight.sql`, put `AND u.UnitType <> 'UNIT_WARRIOR'` after `ERA_MEDIEVAL')))` at the end of the first statement's list |
| Supply sources | A column at 3 tiles, a boat at 2, a fort or airstrip only while a friendly unit stands on it, and it ends when that unit leaves. An embarked unit gives nothing. Test the fort first | The game doesn't update the check as units move. Change that source |
| Garrison, early | In a captured city the loyalty per turn is 22 higher while the unit inside is Supplied than after its column leaves. A Scout never gets the 22. No unit loses health | If supply makes no difference and the city holds, abilities don't reach cities: delete the `UnitAbilityModifiers` rows with `CIVVI_SUPPLY_LOYALTY_` at the end of `Data/Supply.sql`, and say that any garrison holds. If a city keeps losing 22 after the unit left, do the same |
| Commander's bonus | Near a Commander a unit gets +3, supplied or not. Two Commanders don't add up, and a unit near a Great General gets nothing from a Commander | |
| Allied land | Allied and suzerained city-state land counts as friendly | It covers only your own land. Correct the texts |
| Prices | The Supply Column costs about 45 in the Classical Era and 75 in the Medieval, the Militia about 50 and 85, the Commander about 145 and 265, at Standard speed. A column or a Militia takes an average city 2 to 3 turns | Tune the base cost and the progression number |
| Supply Column | Moves 4 from Combustion, shares a tile with a unit and a Medic, and supplies whoever captures it | |
| Medics | 10 on its tile and next to it. Two don't add up. An enemy captures one standing alone | If it is destroyed, change the texts. As a civilian it could be captured, but not share a tile with a column |
| War Caravans | A route between two of your cities pays the sender 1 production per 2 tiles of road, 1 per tile from the Industrial Era, the same from either end. A foreign route pays none | The per-tile effect needs its content pack. Pay a flat amount instead |
| Plunder | A Horseman gets double from a caravan, and the same as a Swordsman from a tile | |
| Raid rewards | Killing the other human's unit outside your borders pays science and culture, for light cavalry only culture. Kills at home and of computer players' units pay nothing extra | |
| Pillaging | Costs 2 movement: a Horseman with 4 left pillages twice, with 1 left it can't. The Depredation promotion still makes it 1. Note what a ship pays for a coastal raid | |
| Militia, early | An enemy Horseman on a mine next to a Militia shows Held by Militia and can't pillage. It can again once the Militia leaves. Also a ship raiding the coast, and a barbarian | Set `PILLAGE_ADVANCED_MOVEMENT_COST` to 99 and let the Militia hand out `MODIFIER_PLAYER_UNIT_ADJUST_ADVANCED_PILLAGING`, so a raider can't pillage on the turn it arrives |
| Militia | Takes 1 population, also when bought. The next costs the same. Repairs keep its charge, a fort uses it. The preview shows +5 in its own land and -10 anywhere else, -20 in all without supply and -7 with it. Neither when it attacks across the border from home. Gold for kills only at home. A Trader next to it is safe. Computer players never train it | |
| Militia's look | A full squad of 4, the infantry of the era, with the population icon on its flag. The production list and Civilopedia show the Warrior's club, because the population icon doesn't exist at those sizes | Point `Data/MilitiaIcons.xml` at `ICON_UNIT_WARRIOR`, or delete the wrong era from `ArtDefs/Units.artdef` |
| Repairs | A pillaged building and district both cost 10%. A new Builder has the usual 3 charges | |
| Corps and armies | With Military Tradition two units merge and a third joins, at +11 and +17. Ships too. Note when computer players start merging | |
| Forts | A Builder raises one outside borders with Masonry, not in woods or next to another fort. The holder heals 10 more. An engineer needs an Armory. Note whether computer players waste Builders on them | |
| Fort combat | A Catapult shows -17 for the defender, a Horseman +5, and nothing on open ground | Use `UNIT_IS_OCCUPYING_DEFENSE_IMPROVEMENT` instead |
| Commander | Stats rise at Castles, Military Science, Combustion and Composites. Next to a barbarian unit it has a Convert Barbarians button: the unit joins you and the Commander stays, and after the second time it is gone. Its model shows a whole group | No button: only melee units may be allowed to have it. Go back to a free recruit at a camp, as in version 0.16.1 |
| Anti-cavalry | A Spearman against a Horseman shows +14 in the preview | |
| Barbarians | A Warrior shows +5, and 5 more from the Classical Era. A Scout shows another +5. Their Archers appear at some point | Lower `BARBARIAN_TECH_PERCENT` to 80 |
| **World Congress, early** | Play or autoplay 30 turns past the start of the Medieval Era. No Congress button or tab, no session, no vote. Capturing a city-state calls no emergency. The government and great people screens still work | A session starts or the turn hangs: turn off Diplomacy and Late Game |
| Diplomatic Favor | Still shows and can be traded with computer players. Note whether selling it brings in too much gold | |
| City-state army | The suzerain's hiring price is about half with Diplomacy and Late Game on. Hired units need supply abroad. For Hungary, Sumer and the Foreign Ministry it costs next to nothing | |
| Spies | Civil Service allows one, at about 145 production in the Medieval Era. Diplomatic Service allows a second | |
| **Spy odds, early** | The mission list shows about 50% for Siphon Funds and 38% for Steal Tech Boost at level 1, then 74% and 63% at level 2 | At 63% and 50%, `LevelProbChange` does nothing. Take the line out |
| Spies in a capital | About 9% and 5% at level 1, 26% and 16% at level 2. Nothing changes in a city-state | At 26% and 16% on level 1, raise the Amount to 4 |
| Gain Sources | Says 1 level. Afterwards a new spy shows about 74% for Siphon Funds | |
| Airlift | Works before Rapid Deployment | The rule is in the game's code. Drop it |
| Rivals | Loads in a bearable time, and `Lua.log` shows `RIVALS fairness` lines ending in `ok`, the same on both Macs | |
| Border War | About 18 starting units fit. With Ready-made Tiles on, it loads and the tiles work, the fort too. The capital can buy a ship on its lake. The game places barbarian camps on so small a map | If Ready-made Tiles still crash it, take the option out. Lower the numbers in `Data/Start.sql` if units are missing |
| Unique units | Playing Egypt, the Maryannu Chariot Archer shows -5 when it attacks a city, once and not twice. A Legion or Eagle Warrior sees 1 tile, and needs supply like a Swordsman or Warrior | |
| Unique supply | A Keshig or Saka Horse Archer in unowned land fights without the -10. A Longship supplies at 3 tiles, a Galley only at 2 | |
| Preset | Restore Defaults shows five players, Dynamic turns and 250 turns | |
| Policy Card Values | The value matches the Policies tab. It assumes the game builds cards with `RealizePolicyCard` | It does nothing and writes a line to `Lua.log` |
| Sharper AI | No first impression in the relationship panel. No launches on Build Only | |

### Online

Compare match codes, switched-on mods and game versions. Play at least 20 turns using the change, save, both leave, load, then have one player drop and rejoin, once with the computer holding the seat.

If it desyncs, copy both `Logs` folders before restarting, retry without mods, then enable half of ours at a time until you find the cause.
