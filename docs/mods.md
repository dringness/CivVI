# Mods in this package

Last updated: 2026-12-27. Nothing here has been tested in the real game yet.

The chosen mods are Better Balanced Game, Better Balanced Maps and Extended Policy Cards. Better Report Screen is included because Extended Policy Cards needs it to show its effects.

## Installed by our package

The installer downloads these from the authors' own GitHub repositories, unmodified and pinned to the commits below. Their files are not stored in this repository. `mods.list` holds the pins.

| | Better Balanced Game | Better Balanced Maps |
| --- | --- | --- |
| Version | 7.5.1 | 1.40.1 |
| Source | https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame | https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts |
| Git tag | `7.5.1` | `1.40.1` |
| Commit | `75788da7a1a35443a8ece91ec0e58c27fa620f30` | `4261c6c696336db7976caa185aabad598e6b53a2` |
| Git tree | `74f7b588a324bb0406f495ac0e486c06bfecf985` | `35b4ebaf8129da55a228cc9a762a1a2c4842d506` |
| Mod id | `cb84075d-5007-4207-b662-c35a5f7be260` | `c88cba8b-8311-4d35-90c3-51a4a5d66542` |
| Files | 231 | 284 |
| Size | 10 MB (about 2 MB compressed) | 424 MB (about 173 MB to download) |
| Needs | Rise and Fall, Gathering Storm | Gathering Storm |
| License | MIT | Apache 2.0 |
| Files to keep | `LICENSE` | `license.txt`, `notice.txt`, `Platforms/MacOS` |

Do not edit these files. The Better Balanced Maps notice asks for the author's permission before a modified version is widely distributed. Our own changes go in a separate mod that loads after both.

Do not change load order by hand. Each mod sets its own in its `.modinfo` file.

## Subscribed on Steam by each player

No license was found for these, so do not commit or bundle their files.

| Mod | Version | Workshop page |
| --- | --- | --- |
| Better Report Screen | 7.0, 22 May 2023 | https://steamcommunity.com/sharedfiles/filedetails/?id=1312585482 |
| Extended Policy Cards | 23 Apr 2021 | https://steamcommunity.com/sharedfiles/filedetails/?id=2266952591 |

Each has one report of trouble on a Mac. If the game misbehaves, turn these two off first.

## Settings for every game

1. Set **Barbarian Tribes** to **Standard**. The default, Balanced, can desync the game in Better Balanced Game 7.5.1 after a save is loaded or a player rejoins. The fix is proposed at https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690 and was not in the mod's main branch on 2026-12-27.
2. Do not pick **Seondeok** (Korea). One group reported that online games would not start with her. They were also running Multiplayer Helper, which this package does not include.
3. Do not enable other map mods. Better Balanced Maps lists Better Balanced Starts, Terra Mirabilis and any other map generation mod as incompatible.

## Future additions to test

Test these only after the mods above survive a full online game.

- **City Lights**, https://steamcommunity.com/sharedfiles/filedetails/?id=2190389813. Adds urban and rural district sets. Needs only the two expansions. Last updated January 2023. Whether it works with Better Balanced Game, online or on a Mac is unknown, and some players report that new games fail to start with it alone. No license found. Test it alone first, then with the set, then online for 50 turns with a save and reload.
- **BBG Expanded**, https://steamcommunity.com/sharedfiles/filedetails/?id=3533091092. Adds civs to Better Balanced Game. Needs New Frontier Pass, several older civ packs and Julius Caesar, so it is an option only if both players own them.
