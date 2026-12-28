# Status

Last updated: 2026-12-28

What the package adds to the game is in the [README](../README.md#what-we-built). The ordered to-do list is in [next-steps.md](next-steps.md).

## Decided

**By the players.** Don't change these without asking them.

- The package is for online games between two human players, who usually play against each other.
- Both players own Rise and Fall and Gathering Storm, and both use the Steam version on a Mac.
- Nothing helps the player who is behind.
- It is distributed from this GitHub repository, and installing it should be trivial. One line installs all of it, our own mods included. Everything needed should come in this one package, without the Steam Workshop where that can be avoided.
- We start from the best existing mods and build our own on top. Our own mods are the heart of the package, and the docs lead with them.
- In the end it should be one package that acts as a single switch. Menu choices are kept to a minimum: four options now cover all the warfare and economy rules. The separate mods get merged once they are proven.
- It builds on Better Balanced Game, Better Balanced Maps and a way to see what each policy card is worth. City Lights is a future addition to test.
- The package gets its own 1v1 map type, which makes a different world every game, is fair to both players and is built for war. The two sides look different, so fairness is measured and close, not exact. One computer player shares the humans' landmass. The center is a dry, open battleground with three passes, and strategic resources get denser with distance from home.
- Computer players should expand, scout and probe more, and value aircraft and air defense more. They should trade sensibly and not dislike players by default, but attack quickly when they see an opening. The one between the two humans is a buffer state that either human can win as an ally. They should build nuclear weapons, and ideally launch them only after being nuked.
- Armies need food. From the Classical Era, human land units in enemy and neutral territory don't heal for free and fight at -5, unless a farm or a Supply Wagon is next to them. Wagons can be captured. This replaces the earlier supply lines rule. Field medics from the Classical Era and pillaging for health or gold go with it. The numbers can still be tuned. An enemy can capture a Medic that stands without a combat unit. This replaces the idea that a Medic shares its unit's damage, which needed a script.
- Capturing the rival's capital does not end the game for now.
- War Caravans: trade routes to distant cities pay production at both ends, other cities than the capital lose some, and distant mines fill the stockpile only while a trader from the capital is near. The numbers are still being tuned.
- Armories, Military Engineers and forts come in the Classical Era, and forts can stand outside borders.
- A trainable Commander fights, gives nearby land units +3, which cuts hunger's -5 to -2, and recruits infantry at barbarian camps once per era.
- Barbarians are weaker everywhere and learn technologies more slowly. Scouts are stronger against them and never go hungry. This balances hunger in neutral land.
- Building rams and siege towers from the woods is parked. The file stays in the draft, and nothing loads it.
- Raiders plunder more from trade routes. Foreign routes no longer pay extra gold.
- Clearer unit roles: stronger flanking, Scouts that see further, cheaper Spearmen, cavalry that is weak against cities and forts, and siege units that break forts.
- No scripts for now. New mechanics must work through the game's data alone. Nothing we built runs a gameplay script.

**While building.** These are working choices that support the decisions above. Change them in a pull request if you find something better.

- The target is the Gathering Storm rules, and the installer supports only Steam on a Mac.
- Better Report Screen shows what each policy card is worth, in its Policies tab. It has no license, so the installer downloads it from its author's own repository and we store no copy.
- Extended Policy Cards, the original choice, is left out. Its author publishes it only on Steam, without a license. Our own draft, Policy Card Values, is written to show the same number when you hover over a card.
- All downloaded mods are pinned to exact versions. [mods.md](mods.md) has the versions, licenses, game settings and known problems.
- Our own changes go in separate mods. We don't edit the files of the mods above.
- The plans assume about three computer players in each game.

## Built so far

Nothing here has been tested in the game, including the chosen mods.

| Work | State |
| --- | --- |
| One-step installer | One line installs the three chosen mods and our own six, with nothing left to fetch from Steam. Run with `base`, it takes ours out and keeps the other three. Its tests pass on Linux and on GitHub's Mac, in temporary folders. A full install with the real downloads passes on Linux, and was last tried on a Mac before Better Report Screen was added. It has not been tested with the game. |
| Automatic checks | GitHub runs `tests/run.sh` on a Mac and `tests/check_mods.py` on Linux for every pull request. They don't download the real mods or load the game. |
| Policy Card Values | Built. A small interface mod is in `drafts/`. Until it is tested, use the Policies tab of Better Report Screen. |
| Two Player Preset | [Planned](plans/two-player-preset.md). A draft mod is in `drafts/`. It passed tests outside the game and has never been loaded in the game. |
| Stronger computer players | [Planned](plans/ai-improvements.md). A draft mod, Sharper AI 0.4, is in `drafts/`. It has six groups of changes, each with its own option in game setup. By default the AI builds nuclear weapons and plans no launches, because an exact "only after being nuked" rule needs a script. It passed checks outside the game and has never been loaded in the game. |
| 1v1 map type | [Planned](plans/map-1v1.md). A draft mod, Rivals 0.7, is in `drafts/`. The players approved the design from images of version 0.5. Since then the center became a little less rich, and the map's picture in game setup got its correct name. It passed tests outside the game and has never been loaded in the game. |
| Border War, a play test scenario | Built. [A small fixed map](../drafts/BorderWar/README.md) where two players start close together with the new units, for testing the warfare rules in a few turns. It passed checks outside the game and has never been loaded in the game. |
| New warfare and economy mechanics | [Planned](plans/warfare-economy.md). A draft mod with nineteen rules behind four options in game setup is in `drafts/`. The players asked for most of them, and four are on trial. It passed checks outside the game and has never been loaded in the game. The biggest unknowns are whether a trader can affect a nearby city, which the ore rule depends on, whether an enemy can capture a Medic instead of destroying it, and whether the Commander and Supply Wagon show their borrowed models. |

Before you start on one of these, look at the open pull requests, so that two people don't do the same work.

Mods to consider later, such as City Lights, are listed in [mods.md](mods.md#future-additions-to-test).

## Open questions

**For the players to decide:**

- Which of the rules on trial do we keep? They are airlift, radar, earlier corps and armies, and pontoon bridges.
- Do both players own New Frontier Pass, or any other DLC? Better Balanced Game needs only the two expansions according to its own files, but an earlier release failed without all of the DLC. BBG Expanded needs New Frontier Pass and more.
- What license should our own work have? None has been chosen.

**To find out in the game:**

- **Which macOS `Mods` folder does the game read?** Evidence from one Mac points to the inner of two folders, and the installer uses that one when it exists. No mod has been seen loading from it yet. See [Where files live](modding-reference.md#where-files-live). Settle this first.
