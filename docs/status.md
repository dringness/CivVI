# Status

Last updated: 2026-12-27

## Decided

- The package is for online games between two human players.
- It targets the Gathering Storm rules. Both players own Rise and Fall and Gathering Storm.
- Both players use the Steam version on a Mac, so that is the setup to build and test for first.
- It is distributed from this GitHub repository, and installing it should take one step.
- We start from the best existing mods, then tune them, then add our own.
- The first version uses Better Balanced Game, Better Balanced Maps and Extended Policy Cards, plus Better Report Screen, which Extended Policy Cards needs. [mods.md](mods.md) has the versions, licenses, required game settings and known problems.
- Each player subscribes to Extended Policy Cards and Better Report Screen on Steam, because we found no license that lets us include them.
- Our own changes go in separate mods. We don't edit the files of the mods above.

None of these mods has been tested in the game by us yet.

## In progress

| Work | State |
| --- | --- |
| One-step installer | Version 0.1.0 is written but held back from the repository until the documentation is in place. It installs one placeholder mod that changes no gameplay. It has been tested in simulated folders on Linux, but not on a real Mac or Windows PC, or with the game. |
| Custom tweaks and new mods | Design under way. Nothing is settled or built. |

Before you start on one of these, check with the other contributor. The current work may not be pushed yet.

Mods to consider later, such as City Lights, are listed in [mods.md](mods.md#future-additions-to-test).

## Open questions

- **Which macOS `Mods` folder does the game read?** Evidence from one Mac points to the inner of two folders, and the installer uses that one when it exists. No mod has been seen loading from it yet. See [Where files live](modding-reference.md#where-files-live). Both players are on Macs, so settle this first. It needs a Mac with the game installed.
- Does either player own DLC beyond the two expansions? An earlier Better Balanced Game release failed without all of the DLC, so test 7.5.1 with only the two expansions.
- Will the two players compete, or play together against the AI? The chosen balance mods are built for competitive play.
- What license should our own work have? None has been chosen.
