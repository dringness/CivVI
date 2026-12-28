# CivVI for two players

A mod package for two people playing Civilization VI together online, on Steam for Mac. One pasted line installs everything, and the same line updates it. You don't need the Steam Workshop.

**Not tested in the real game yet.** See [docs/status.md](docs/status.md).

## What you get

| Mod | What it does | How it arrives |
| --- | --- | --- |
| Better Balanced Game 7.5.1 | Rebalances civs, units, wonders and policies | Installed for you |
| Better Balanced Maps 1.40.1 | Fair starting positions and more map types | Installed for you |
| Better Report Screen 7.0 | Clearer reports, with a Policies tab that shows what each policy card is worth | Installed for you |
| Warfare and Economy | Our new rules: food for armies, medics, forts, a Commander, war caravans and clearer unit roles | Ours, installed for you |
| Rivals 1v1 Map | A new world every game, built for a war between two players | Ours, installed for you |
| Sharper AI | Computer players that expand, scout, trade and strike better | Ours, installed for you |
| Two Player Preset | Fills in the right game settings for two rivals | Ours, installed for you |
| Policy Card Values | Shows what a policy card is worth when you hover over it | Ours, installed for you |
| Border War | A small test map for trying the new rules. It changes nothing unless you pick it | Ours, installed for you |

You both need Rise and Fall and Gathering Storm.

## Install or update

1. Start Civilization VI once so it creates its folders, then quit it.
2. Press Command and Space, type `Terminal`, press Return.
3. Paste this line and press Return. The first run downloads about 175 MB and needs about 1.2 GB of free space while it works.

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash
```

It ends with a match code such as `1A2B-3C4D`.

## Before every game

1. Compare match codes. The same code means all installed mods are identical on both Macs. If the codes differ, both run the install line again.
2. In the game, open **Additional Content**, then **Mods**, and enable the same mods on both Macs.
3. In game setup, set **Barbarian Tribes** to **Standard**. The default setting in Better Balanced Game 7.5.1 can knock the two games out of sync after loading a save or rejoining.
4. Avoid the leader **Seondeok** for now.

The match code does not cover which mods are switched on, or the version of the game itself.

## Play with our new rules

**Our own mods have passed checks outside the game, and nobody has loaded them in the game yet.** Start with the [play test guide](docs/play-test.md). It says which mods and options to turn on and what to look for. The [cheat sheet](docs/cheat-sheet.md) explains the rules on one page.

If one of our mods breaks a game, this line takes all of ours out and keeps the other three. Both players run it. The normal install line puts ours back.

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- base
```

### See the rules

The interactive guide explains every new rule with pictures and small boards you can play with. It works on a phone too. GitHub shows the file as code, so open it on your own computer. Paste this into Terminal, and it lands on your Desktop and opens in your browser:

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/docs/game-guide.html -o ~/Desktop/game-guide.html && open ~/Desktop/game-guide.html
```

To read it on a phone, send yourself that file. It is one file and needs no internet connection.

## Check your files

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- check
```

## Uninstall

Quit the game, then run:

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- uninstall
```

This removes only what the package installed. If a mod with the same folder name was there before, it is put back.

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
- `workshop.list` names Steam Workshop mods that players must subscribe to. It is empty, because everything now comes from the authors' GitHub repositories.
- `mods/` is for our own mods that have passed testing, one folder each. It does not exist until we have one.
- `drafts/` holds our own mods that haven't passed testing in the game. The installer installs them too, unless it is run with `base`.
- Raise `VERSION` with every change. Run `tests/run.sh --real` before publishing.
- To move a mod to a new version, change its commit in `mods.list` and run the install. It stops because the fingerprint is out of date. Compute the new one from a folder holding only the unpacked mod, named as in `mods.list`. Do this on a Mac, because Linux can give a different fingerprint for a mod with accented file names, and the installer would then refuse that mod:

```
LC_ALL=C; export LC_ALL; find FOLDER -type f ! -name .DS_Store ! -name '._*' -print0 | xargs -0 shasum -a 256 | sort -k2 | shasum -a 256
```

## Credits

[Better Balanced Game](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame) (MIT) and [Better Balanced Maps](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts) (Apache 2.0) belong to their authors and are installed unmodified, with their license files. [Better Report Screen](https://github.com/Infixo/Civ6-Better-Report-Screen) belongs to Infixo. It has no license, so this repository holds no copy. Each Mac downloads it, unmodified, from Infixo's own repository. The interactive guide includes the [Barlow](https://github.com/jpt/barlow) typeface, under the [SIL Open Font License](licenses/Barlow-OFL.txt).
