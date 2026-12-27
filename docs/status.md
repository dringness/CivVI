# Status

Last updated: 2026-12-27

## Decided

- The package is for online games between two human players.
- It targets the Gathering Storm rules. Both players own Rise and Fall and Gathering Storm.
- It is distributed from this GitHub repository, and installing it should take one step.
- We start from the best existing mods, then tune them, then add our own.

## In progress

| Work | State |
| --- | --- |
| One-step installer | Version 0.1.0 is written and installs one placeholder mod that changes no gameplay. It has been tested in simulated folders on Linux, but not on a real Mac or Windows PC, or with the game. |
| Choosing which existing mods to include | Research under way. No list is settled. |
| Custom tweaks and new mods | Design under way. Nothing is settled or built. |

Before you start on one of these, check with the other contributor. The current work may not be pushed yet.

## Open questions

- **Which macOS `Mods` folder does the game read?** Installer 0.1.0 uses the outer one, but evidence from one Mac points to the inner one. See [Where files live](modding-reference.md#where-files-live). Settle this before anyone relies on the installer on a Mac.
- Which operating system and store (Steam, Epic or another) will each player use? One player is on a Mac. This affects whether you can play together at all. See [Playing across platforms](modding-reference.md#playing-across-platforms).
- Does either player own DLC beyond the two expansions?
- Which existing mods may we redistribute, and which must each player get from the Steam Workshop?
- What license should our own work have? None has been chosen.
