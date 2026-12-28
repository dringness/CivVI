# Status

Last updated: 2026-12-27

The ordered to-do list is in [next-steps.md](next-steps.md).

## Decided

**By the players.** Don't change these without asking them.

- The package is for online games between two human players, who usually play against each other.
- Both players own Rise and Fall and Gathering Storm, and both use the Steam version on a Mac.
- Nothing helps the player who is behind.
- It is distributed from this GitHub repository, and installing it should be trivial.
- We start from the best existing mods, then tune them, then add our own.
- The first version uses Better Balanced Game, Better Balanced Maps and Extended Policy Cards. City Lights is a future addition to test.
- The package gets its own 1v1 map type, which makes a different world every game, is fair to both players and is built for war. The two sides look different, so fairness is measured and close, not exact. One computer player shares the humans' landmass.
- Computer players should expand, scout and probe more, and value aircraft and air defense more. They should trade sensibly and not dislike players by default, but attack quickly when they see an opening. The one between the two humans is a buffer state that either human can win as an ally. They should build nuclear weapons, and ideally launch them only after being nuked.
- Supply lines stay: human land units stop healing for free in enemy territory. Field medics from the Classical Era and pillaging for health or gold go with them. All three are drafted and can still be tuned.
- Capturing the rival's capital does not end the game for now.
- No other new mechanics until the first game session. The ones already drafted wait for it too.

**While building.** These are working choices that support the decisions above. Change them in a pull request if you find something better.

- The target is the Gathering Storm rules, and the installer supports only Steam on a Mac.
- Better Report Screen is included because Extended Policy Cards needs it.
- Each player subscribes to those two on Steam, because we found no license that lets us include them.
- The two Better Balanced mods are pinned to exact versions. [mods.md](mods.md) has the versions, licenses, game settings and known problems.
- Our own changes go in separate mods. We don't edit the files of the mods above.
- The plans assume about three computer players in each game.

## Built so far

Nothing here has been tested in the game, including the chosen mods.

| Work | State |
| --- | --- |
| One-step installer | Version 0.2.1 installs the two Better Balanced mods and points players to the two Steam mods. Its tests pass on a real Mac, using temporary folders and the real mod downloads. It has not been tested with the game. |
| Automatic checks | GitHub runs `tests/run.sh` and `tests/check_mods.py` on a Mac for every pull request. They don't download the real mods or load the game. |
| Two Player Preset | [Planned](plans/two-player-preset.md). A draft mod is in `drafts/`. It passed tests outside the game and has never been loaded in the game. |
| Stronger computer players | [Planned](plans/ai-improvements.md). A draft mod, Sharper AI 0.4, is in `drafts/`. It has six groups of changes, each with its own option in game setup. By default the AI builds nuclear weapons and plans no launches, because an exact "only after being nuked" rule needs a script. It passed checks outside the game and has never been loaded in the game. |
| 1v1 map type | [Planned](plans/map-1v1.md). A draft mod, Rivals 0.3, is in `drafts/`. The players still need to review it, and it has never been loaded in the game. |
| New warfare and economy mechanics | [Planned](plans/warfare-economy.md). Supply lines, field medics and pillaging are approved, and the rest is still open. A draft mod with eight mechanics, each with its own switch in game setup, is in `drafts/` and has never been loaded in the game. |

Before you start on one of these, look at the open pull requests, so that two people don't do the same work.

Mods to consider later, such as City Lights, are listed in [mods.md](mods.md#future-additions-to-test).

## Open questions

**For the players to decide:**

- Which of the other warfare and economy mechanics do we keep? The draft also has airlift, radar, early corps and armies, commerce raiding and pontoon bridges.
- Does version 0.3 of the map look right? See the [map plan](plans/map-1v1.md), which has example maps.
- Do both players own New Frontier Pass, or any other DLC? Better Balanced Game needs only the two expansions according to its own files, but an earlier release failed without all of the DLC. BBG Expanded needs New Frontier Pass and more.
- What license should our own work have? None has been chosen.

**To find out in the game:**

- **Which macOS `Mods` folder does the game read?** Evidence from one Mac points to the inner of two folders, and the installer uses that one when it exists. No mod has been seen loading from it yet. See [Where files live](modding-reference.md#where-files-live). Settle this first.
