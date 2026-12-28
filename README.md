# CivVI for two players

**A Civilization VI overhaul for two rivals playing online.** You share one continent with a mountain range between you and three ways through it. Armies need food, caravans carry the iron home, and the computer player between you can side with either of you. New map, new units, new rules of war, one line to install.

![The Rivals map in one picture: two capitals, three passes, two waterways and a buffer state between them](docs/the-front.png)

**See it first:** the [interactive guide](#see-the-rules) lets you try every new rule on small boards, and the [cheat sheet](docs/cheat-sheet.md) has them on one page.

> **New and untested in the game.** Our mods have passed checks outside Civilization VI, and nobody has loaded them in the game yet. The [play test guide](docs/play-test.md) says how to start.

## What we built

### A new world every game

**Rivals** is our own map type for a war between two people. Your sides look different, and the script measures both and rolls again if one is ahead. An open pass suits cavalry, a one-tile pass suits defenders, and a shore pass suits fleets. Two waterways let ships sail past the whole front. The richest resources lie far from home, and the center is richest of all.

### New rules of war

- **Food and Supply Wagons:** from the Classical Era, your army goes hungry outside friendly land, in enemy and neutral land alike. It fights worse and stops healing, unless a farm or a Supply Wagon is close. Wagons can be stolen.
- **War Caravans:** trade with your distant cities makes both ends stronger. Their iron and oil reach you only while a caravan from your capital is near them, so guard yours and hunt your rival's.
- **The Commander:** a new unit you train. It fights like cavalry, strengthens the troops around it, and wins you a free infantry unit the first time it reaches a barbarian camp in each era.
- **Early forts and engineers:** build forts from the Classical Era, even outside your borders, and hold a pass with them.
- **Field Medics:** they arrive in the Classical Era, travel with your units and heal them in the field. Guard them, because an enemy can take them.
- **Pillaging with a purpose:** farms and pastures give health, mines and quarries give gold.
- **A job for every unit:** forts stop cavalry, siege breaks forts, and cavalry runs down siege in the open. Flanking pays more, Scouts see further and Spearmen are cheap.
- **Weaker barbarians, braver Scouts:** everyone fights barbarians at an advantage, Scouts most of all, and barbarians learn new technologies later.
- **On trial:** pontoon bridges, earlier corps and armies, radar and earlier airlifts.

Four options in game setup cover all of these rules: **Trade and Caravans**, **Army Logistics**, **Combat** and **Late Game**. They start switched on. In the end they become one switch, and none of the rules runs a script during play.

### Computer players worth courting

**Sharper AI** makes computer players expand faster, scout more, and build aircraft and air defense. They start neutral toward both of you, trade more often, and strike when you leave a city open. They build nuclear weapons, and by default they plan no launches.

### Made for the two of you

- **Border War:** a small test map where both sides start with the new units, so you can try most of the war rules in about ten turns.
- **Two Player Preset:** fills in the game settings for two rivals.
- **Policy Card Values:** hover over a policy card to see what it is worth right now.
- **One installer:** it gives both Macs identical files and a short code to prove it.

## What it builds on

The package also installs three excellent mods by other people, unmodified. They are the foundation, and our own mods load on top.

| Mod | What it does |
| --- | --- |
| Better Balanced Game 7.5.1 | Rebalances civs, units, wonders and policies |
| Better Balanced Maps 1.40.1 | Fair starting positions and more map types |
| Better Report Screen 7.0 | Clearer reports, and the numbers behind Policy Card Values |

See [Credits](#credits) for their authors and licenses.

## Install or update

You both need Civilization VI on Steam for Mac, with Rise and Fall and Gathering Storm. You don't need the Steam Workshop. The same line updates everything later.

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

Start with the [play test guide](docs/play-test.md). It says which mods and options to turn on in your first games, and what to look for.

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
