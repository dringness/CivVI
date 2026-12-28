# Play test guide

How to play the new rules for the first time: what to install, which options to turn on, and what to watch for. Print or send the [cheat sheet](cheat-sheet.md) for the rules themselves.

**Nothing here has been run in the game yet, so expect problems.** The long list of options is only for testing. The goal is one package with a single switch.

Start small. If everything is on and something breaks, you won't know what caused it.

| Session | Who | What is on |
| --- | --- | --- |
| [Solo check](#1-solo-check) | One player | The three installed mods, then the Game 1 set |
| [Game 1](#4-game-1-the-core) | Both | The map, food and wagons, medics, forts, unit changes |
| [Game 2](#5-game-2-caravans-and-the-commander) | Both | Game 1, plus War Caravans, the Commander and smarter computer players |
| [Later](#6-later) | Both | Everything else, one or two at a time |

## 1. Solo check

One player does this first, so the other doesn't wait around. Allow about an hour.

1. Follow [First game session](testing.md#first-game-session). It checks that the game loads the three installed mods.
2. Add our drafts, as described in the next section.
3. Set up a single-player game with the [Game 1](#4-game-1-the-core) mods and options. Play 10 turns, save, quit to the desktop and load the save.
4. Train a **Supply Wagon** (needs The Wheel). It should look like a Trader. If it shows as Warriors or as nothing, note it. The unit may still work.

If the game doesn't start or an option is missing, stop there and [report it](#what-to-write-down).

## 2. Add our drafts

Our own mods are drafts, so the install line leaves them out. **Both players** do this, on the same day, after running the [install line](../README.md#install-or-update).

1. Quit the game. Press Command and Space, type `Terminal`, press Return.
2. Paste all of this and press Return:

```bash
(
  set -e
  D="$HOME/Library/Application Support/Sid Meier's Civilization VI"
  if [ -d "$D/Sid Meier's Civilization VI" ]; then D="$D/Sid Meier's Civilization VI"; fi
  cd "$D/Mods"
  T=$(mktemp -d)
  curl -fsSL https://github.com/dringness/CivVI/archive/refs/heads/main.tar.gz | tar -xz -C "$T"
  for n in TwoPlayerPreset Rivals1v1 WarfareEconomyDraft SharperAI PolicyCardValues; do
    rm -rf "./$n"
    cp -R "$T/CivVI-main/drafts/$n" .
  done
  rm -rf "$T"
  export LC_ALL=C
  echo "Drafts are in: $PWD"
  echo "Draft code:"
  find TwoPlayerPreset Rivals1v1 WarfareEconomyDraft SharperAI PolicyCardValues -type f ! -name .DS_Store -print0 | xargs -0 shasum -a 256 | sort -k2 | shasum -a 256 | cut -c1-8
)
```

3. Compare the draft code it prints. It must be the same on both Macs. If it differs, both paste it again. The installer's own match code doesn't cover the drafts.

If the solo check showed that the game reads the other `Mods` folder, change the line starting `cd` to that folder.

To get newer drafts, paste it again. To remove them, delete those five folders from the `Mods` folder. The installer's uninstall line leaves them there.

## 3. Find the options

**Turn on the mods.** In the main menu, open **Additional Content**, then **Mods**. Enable the mods listed for your game and disable the rest, the same on both Macs.

**Set the options.** Each new rule has its own line in the game's setup screen, with a menu that says **On** or **Off**. Only the host sets them.

1. The host opens **Multiplayer**, picks internet play and creates a game. The setup screen opens. It is where you also pick the map and game speed.
2. Set the ruleset to **Gathering Storm**.
3. Scroll the main list of game options to the end, below entries like game speed and city-states. Our lines have the names in the tables below, such as **Food Supply** or **Field Medics**. Hover over a name to read what it does.
4. Set them as listed for your game, then confirm the settings and invite your friend.
5. In the lobby, both players read through **Game Summary** and check that the options match. The host can go back with **Game Setup**.

If the lines are missing, the mod isn't enabled or didn't load. In single-player the same lines are under **Create Game**, then **Advanced Setup**.

These steps come from reading a published copy of the lobby's code. If a button has another name in your game, please correct it here.

## 4. Game 1: the core

**Mods to enable:** Better Balanced Game, Better Balanced Maps, Better Report Screen, Two Player Preset, Rivals 1v1 Map, Warfare and Economy (draft).

**Setup:** map **Rivals (1v1)**, size **Small**, two humans and three computer players, **Online** speed, Barbarian Tribes **Standard**, all game modes off. The preset should fill in most of this except the map.

| Leave on | Turn off |
| --- | --- |
| Food Supply | War Caravans |
| Field Medics | Caravans Haul Ore |
| Pillage for Health or Gold | Commander |
| Early Forts and Engineers | Commerce Raiding |
| Stronger Flanking | Pontoon Bridges |
| Sharp-eyed Scouts | Early Corps and Armies |
| Cheap Spearmen | Radar |
| Cavalry Raids | Airlift with Advanced Flight |
| Siege Breaks Forts | |

Leave Field Siege Works and Medics Share Damage off. They start that way.

**Around turn 20, stop and test the connection.** Save, both leave, load the save and play on. Then one player disconnects and rejoins. If the game reports that you are out of sync, follow [If the game desyncs](testing.md#if-the-game-desyncs), then start again with only the three installed mods.

**Watch for:**

- Does the map feel fair, and do the three passes give you real choices?
- From the Classical Era, does a unit deep in enemy territory show **Hungry** and -5 in the combat preview? Does that go away next to a farm or a wagon?
- Does a farm still feed units after it is pillaged? We expect so, but can't tell from the files.
- Can invasions still succeed, or does hunger make defending too easy? Is a wagon worth 1 population?
- Try to capture a wagon. Does it feed your units afterwards?
- Are Medics worth 110 production, and do they arrive in time to matter?
- Does anyone build forts? Does the combat preview show the cavalry and siege effects when you hover over a unit in one?
- Are cheap Spearmen too good in the first 30 turns?

## 5. Game 2: caravans and the Commander

Play this once Game 1 has passed its save and rejoin test.

**Add the mod** Sharper AI, and leave its options as they are. **Turn on** War Caravans, Caravans Haul Ore and Commander. Keep the rest as in Game 1.

**Test the ore rule first, solo.** It is the least certain part. Improve a strategic resource in a city 10 or more tiles from your capital. It should send nothing. Then send a Trader built in the capital there. It should send 6 a turn while the Trader is within 3 tiles. If nothing changes, turn **Caravans Haul Ore** off and keep War Caravans.

**Watch for:**

- Is it worth settling far away and protecting the route?
- Does cutting your rival's caravan hurt enough to be worth it?
- Does the 15% production loss feel unfair before your routes are running?
- Does the Commander look like Horsemen, and does its strength rise as you learn new technologies? Is +3 noticeable without being decisive?
- Does reaching a barbarian camp give exactly one infantry unit per era, also after loading a save?
- Do computer players trade sensibly, and attack when you are weak?
- Repeat the save and rejoin test. These rules treat humans and computers differently, so a dropped player is the likeliest cause of a desync.

## 6. Later

Add one or two at a time, in any order:

- Commerce Raiding, Pontoon Bridges, Early Corps and Armies, Radar, Airlift with Advanced Flight. **You haven't decided whether to keep these five**, so note whether each is worth having.
- Field Siege Works, an experiment. Move a Military Engineer into woods outside your territory and choose its promotion to build a Battering Ram or a Siege Tower. Each costs one build charge.
- The mod Policy Card Values, which shows what a policy is worth when you hover over its card.
- Medics Share Damage, last. It is the only one that runs a script during play, so it has the highest desync risk.

## What to write down

Tell whoever maintains this package, or open an [issue](https://github.com/dringness/CivVI/issues):

- Which game it was, the turn, and which options were on
- What you expected and what happened
- For a rule that felt wrong: too strong, too weak or confusing
- One thing to change before the next game

The repository is public, so describe log lines instead of attaching log files. Contributors record results in [`drafts/README.md`](../drafts/README.md). The full checklists are in the [warfare draft's README](../drafts/WarfareEconomyDraft/README.md#check-in-the-game) and the [plans](plans).
