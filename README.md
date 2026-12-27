# CivVI for two players

A mod package for two people playing Civilization VI together online, on Steam for Mac. One pasted line installs it, and the same line updates it.

**Not tested in the real game yet.** See [docs/status.md](docs/status.md).

## What you get

| Mod | What it does | How it arrives |
| --- | --- | --- |
| Better Balanced Game 7.5.1 | Rebalances civs, units, wonders and policies | Installed for you |
| Better Balanced Maps 1.40.1 | Fair starting positions and more map types | Installed for you |
| Better Report Screen | Clearer reports, needed by the next one | You subscribe on Steam |
| Extended Policy Cards | Shows what each policy card is worth | You subscribe on Steam |

You both need Rise and Fall and Gathering Storm.

## Install or update

1. Subscribe to [Better Report Screen](https://steamcommunity.com/sharedfiles/filedetails/?id=1312585482) and [Extended Policy Cards](https://steamcommunity.com/sharedfiles/filedetails/?id=2266952591) on Steam.
2. Start Civilization VI once so it creates its folders and Steam finishes the downloads, then quit it.
3. Press Command and Space, type `Terminal`, press Return.
4. Paste this line and press Return. The first run downloads about 175 MB and needs about 1.2 GB of free space while it works.

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash
```

It ends with a match code such as `1A2B-3C4D`.

## Before every game

1. Compare match codes. The same code means all four mods are identical on both Macs. If the codes differ, both run the install line again.
2. In the game, open **Additional Content**, then **Mods**, and enable the same mods on both Macs.
3. In game setup, set **Barbarian Tribes** to **Standard**. The default setting in Better Balanced Game 7.5.1 can knock the two games out of sync after loading a save or rejoining.
4. Avoid the leader **Seondeok** for now.

The match code does not cover which mods are switched on, or the version of the game itself.

## Check your files

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- check
```

## Uninstall

Quit the game, then run:

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- uninstall
```

This removes only what the package installed. If a mod with the same folder name was there before, it is put back. Unsubscribe from the two Steam mods on Steam.

## If something goes wrong

- **"Could not find Civilization VI"**: start the game once, quit it, and run the line again.
- **"does not seem to be installed"**: old saves and settings stay behind when the game is removed. The mods are ready for when you install the game.
- **"You also have a Steam Workshop copy"**: unsubscribe from that mod on Steam so only one copy loads.
- **Mods do not show up in the game**: tell whoever maintains this package which folder the installer printed. Your Mods folder may be in a different place.
- **Where are my backups?** In `CivVI-2P-installer/backups`, beside the Mods folder. The installer never touches your saves.

## Help build it

Start with [CONTRIBUTING.md](CONTRIBUTING.md). Coding agents should read [AGENTS.md](AGENTS.md). What to do next is in [docs/next-steps.md](docs/next-steps.md), and what is decided or still open is in [docs/status.md](docs/status.md).

## For maintainers

- `mods.list` names the mods downloaded from their authors, each fixed to one commit and one fingerprint. The installer refuses anything that does not match.
- `workshop.list` names the Steam Workshop mods.
- `mods/` is for our own mods, one folder each. It does not exist until we have one.
- Raise `VERSION` with every change. Run `tests/run.sh --real` before publishing.
- To move a mod to a new version, change its commit in `mods.list` and run the install. It stops because the fingerprint is out of date. Compute the new one from a folder holding only the unpacked mod, named as in `mods.list`. Do this on a Mac, because Linux can give a different fingerprint for a mod with accented file names, and the installer would then refuse that mod:

```
LC_ALL=C; export LC_ALL; find FOLDER -type f ! -name .DS_Store ! -name '._*' -print0 | xargs -0 shasum -a 256 | sort -k2 | shasum -a 256
```

## Credits

[Better Balanced Game](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame) (MIT) and [Better Balanced Maps](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts) (Apache 2.0) belong to their authors and are installed unmodified, with their license files. Better Report Screen and Extended Policy Cards come straight from Steam because no license allowing copies was found.
