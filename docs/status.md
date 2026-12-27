# Status

Last updated: 2026-12-27

## Decided

- The package is for online games between two human players.
- It targets the Gathering Storm rules. Both players own Rise and Fall and Gathering Storm.
- Both players use the Steam version on a Mac, and the installer supports only that.
- The players usually play against each other.
- We don't help the player who is behind. A catch-up bonus was considered and rejected.
- It is distributed from this GitHub repository, and installing it should take one step.
- We start from the best existing mods, then tune them, then add our own.
- The first version uses Better Balanced Game, Better Balanced Maps and Extended Policy Cards, plus Better Report Screen, which Extended Policy Cards needs. [mods.md](mods.md) has the versions, licenses, required game settings and known problems.
- Each player subscribes to Extended Policy Cards and Better Report Screen on Steam, because we found no license that lets us include them.
- Our own changes go in separate mods. We don't edit the files of the mods above.

None of these mods has been tested in the game by us yet.

## In progress

| Work | State |
| --- | --- |
| One-step installer | Version 0.2.1 installs the two Better Balanced mods and points players to the two Steam mods. Its tests pass on a real Mac, using temporary folders and the real mod downloads. It has not been tested with the game. |
| Two Player Preset | [Planned](plans/two-player-preset.md). Not built. |
| Stronger computer players | [Planned](plans/ai-improvements.md). A draft mod, Sharper AI, is in `drafts/` and has never been loaded in the game. |
| 1v1 map type | [Planned](plans/map-1v1.md). A draft mod, Rivals, is in `drafts/` and has never been loaded in the game. |
| New warfare and economy mechanics | [Proposed](plans/warfare-economy.md), not approved. A draft mod of the first pack and pontoon bridges is in `drafts/` and has never been loaded in the game. |

Before you start on one of these, check with the other contributor. The current work may not be pushed yet.

Mods to consider later, such as City Lights, are listed in [mods.md](mods.md#future-additions-to-test).

## Open questions

- **Which macOS `Mods` folder does the game read?** Evidence from one Mac points to the inner of two folders, and the installer uses that one when it exists. No mod has been seen loading from it yet. See [Where files live](modding-reference.md#where-files-live). Both players are on Macs, so settle this first. It needs a Mac with the game installed.
- Does either player own DLC beyond the two expansions? An earlier Better Balanced Game release failed without all of the DLC, so test 7.5.1 with only the two expansions.
- What license should our own work have? None has been chosen.
