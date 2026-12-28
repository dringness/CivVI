# The outside mods in this package

Last updated: 2026-12-28. Nothing here has been tested in the real game yet.

This page covers the three mods by other authors that the package builds on. Our own mods, the bigger part of the package, are in the [README](../README.md#what-we-built) and [`drafts/`](../drafts/README.md). The three are Better Balanced Game, Better Balanced Maps and Better Report Screen. Better Report Screen shows what each policy card is worth, in its Policies tab.

## Installed by our package

The installer downloads these from the authors' own GitHub repositories, unmodified and pinned to the commits below. Their files are not stored in this repository. `mods.list` holds the pins.

| | Better Balanced Game | Better Balanced Maps | Better Report Screen |
| --- | --- | --- | --- |
| Version | 7.5.1 | 1.40.1 | 7.0 |
| Source | https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame | https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts | https://github.com/Infixo/Civ6-Better-Report-Screen |
| Git tag | `7.5.1` | `1.40.1` | none, last commit of 22 May 2023 |
| Commit | `75788da7a1a35443a8ece91ec0e58c27fa620f30` | `4261c6c696336db7976caa185aabad598e6b53a2` | `169d59cdddac3c80f6a4829ef063f327b4e6e456` |
| Git tree | `74f7b588a324bb0406f495ac0e486c06bfecf985` | `35b4ebaf8129da55a228cc9a762a1a2c4842d506` | `79035b111d91463c8e65c327d6a07d81b84d7cee` |
| Mod id | `cb84075d-5007-4207-b662-c35a5f7be260` | `c88cba8b-8311-4d35-90c3-51a4a5d66542` | `6f2888d4-79dc-415f-a8ff-f9d81d7afb53` |
| Files | 231 | 284 | 33 |
| Size | 10 MB (about 2 MB compressed) | 424 MB (about 173 MB to download) | under 1 MB |
| Needs | Rise and Fall, Gathering Storm | Gathering Storm | nothing else |
| License | MIT | Apache 2.0 | none found |
| Files to keep | `LICENSE` | `license.txt`, `notice.txt`, `Platforms/MacOS` | all |

Do not edit these files. The Better Balanced Maps notice asks for the author's permission before a modified version is widely distributed. Our own changes go in a separate mod that loads after both.

**Better Report Screen has no license**, so never copy its files into this repository or publish a changed version. Downloading it from Infixo's own public repository is the most we do. If Infixo removes it, the installer stops with a download error, and we need another source or Infixo's permission.

Do not change load order by hand. Each mod sets its own in its `.modinfo` file.

## Extended Policy Cards

This was one of the first chosen mods. It shows a policy card's worth when you hover over the card, using Better Report Screen's calculation. Its author, Aristos, publishes it only on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=2266952591), without a license. GitHub has copies uploaded by other people, which we don't use because none shows the author's permission.

- **Now:** the Policies tab in Better Report Screen shows the same numbers.
- **On the cards:** our own Policy Card Values, in `drafts/PolicyCardValues`, is written to show them when you hover. The installer includes it, and it still needs a test in the game.
- **If you want the original anyway:** both players can subscribe on Steam. Then leave Policy Card Values off, because both change the same screen.

Better Report Screen and Extended Policy Cards each have one report of trouble on a Mac. If the game misbehaves, turn Better Report Screen off first.

## Settings for every game

1. Set **Barbarian Tribes** to **Standard**. The default, Balanced, can desync the game in Better Balanced Game 7.5.1 after a save is loaded or a player rejoins. The fix is proposed at https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690 and was not in the mod's main branch on 2026-12-27.
2. Do not pick **Seondeok** (Korea). One group reported that online games would not start with her. They were also running Multiplayer Helper, which this package does not include.
3. Do not enable other map mods. Better Balanced Maps lists Better Balanced Starts, Terra Mirabilis and any other map generation mod as incompatible.

## Future additions to test

Test these only after the mods above survive a full online game.

- **City Lights**, https://steamcommunity.com/sharedfiles/filedetails/?id=2190389813. Adds urban and rural district sets. Needs only the two expansions. Last updated January 2023. Whether it works with Better Balanced Game, online or on a Mac is unknown, and some players report that new games fail to start with it alone. No license found. Test it alone first, then with the set, then online for 50 turns with a save and reload.
- **BBG Expanded**, https://steamcommunity.com/sharedfiles/filedetails/?id=3533091092. Adds civs to Better Balanced Game. Needs New Frontier Pass, several older civ packs and Julius Caesar, so it is an option only if both players own them.
