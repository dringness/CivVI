# Status

Last updated: 2026-12-27

## Decided

- The package is for online games between two human players.
- It targets the Gathering Storm rules. Both players own Rise and Fall and Gathering Storm.
- Both players use the Steam version on a Mac, so that is the setup to build and test for first.
- It is distributed from this GitHub repository, and installing it should take one step.
- We start from the best existing mods, then tune them, then add our own.
- The first version uses the three existing mods below. None has been tested in the game by us yet.

### Chosen mods

| Mod | What it does | Can we include its files? |
| --- | --- | --- |
| [Better Balanced Game](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame) 7.5.1 | Rebalances civilizations, units, wonders and policies for multiplayer | Yes, MIT license |
| [Better Balanced Maps](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts) 1.40.1 | Fairer starting positions and more map types | Yes, unmodified, Apache 2.0 license |
| Extended Policy Cards | Shows what each policy card is worth | Not so far. We found no license |

Extended Policy Cards also needs Better Report Screen, and we found no license for that either.

Keep the license and notice files with any mod we include. The Better Balanced Maps notice asks for the author's permission before a modified version is widely distributed. Put our own tweaks in separate mods that load after these, instead of editing their files.

### Known problems with the chosen mods

These come from research, not from our own play.

- **Set Barbarian Tribes to Standard in game setup.** Better Balanced Game 7.5.1 can desync at its default setting after a save is loaded or a player rejoins. A [fix is proposed](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690) but was not in the mod on 2026-12-27.
- **Avoid Seondeok (Korea).** One group using these two balance mods with Multiplayer Helper reported that games with her won't start.
- **Extended Policy Cards may not work on a Mac.** One user reported that it stopped working there.

## In progress

| Work | State |
| --- | --- |
| One-step installer | Version 0.1.0 is written but held back from the repository until the documentation is in place. It installs one placeholder mod that changes no gameplay. It has been tested in simulated folders on Linux, but not on a real Mac or Windows PC, or with the game. |
| Custom tweaks and new mods | Design under way. Nothing is settled or built. |

Before you start on one of these, check with the other contributor. The current work may not be pushed yet.

## Future additions to test

None of these is part of the package. Test them one at a time, after the chosen mods work online.

| Mod | What it adds | Before adding it |
| --- | --- | --- |
| City Lights | Urban and rural sets of districts | Test it with Better Balanced Game and online, because we found no confirmation that either works. It was last updated in January 2023. It runs on the two expansions both players own. |
| BBG Expanded | Not described here yet | Suggested in our research, not chosen. It only makes sense if both players own New Frontier Pass and the older civilization packs, which we don't know. |

Check the license of each before including its files.

## Open questions

- **Which macOS `Mods` folder does the game read?** Installer 0.1.0 uses the outer one, but evidence from one Mac points to the inner one. See [Where files live](modding-reference.md#where-files-live). Both players are on Macs, so settle this first. It needs a Mac with the game installed.
- Does either player own DLC beyond the two expansions? An earlier Better Balanced Game release failed without all of the DLC, so test 7.5.1 with only the two expansions.
- How will players get Extended Policy Cards and Better Report Screen, given that we found no license for either?
- Will the two players compete, or play together against the AI? The chosen balance mods are built for competitive play.
- What license should our own work have? None has been chosen.
