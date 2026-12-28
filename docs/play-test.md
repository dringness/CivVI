# Play test guide

How to play the new rules for the first time: what to install, which options to turn on, and what to watch for. The rules themselves are in the [interactive guide](../README.md#see-the-rules) and, on one page, the [cheat sheet](cheat-sheet.md).

**Nothing here has been run in the game yet, so expect problems.** The four options for our rules are only for testing. The goal is one package with a single switch.

Start small. If everything is on and something breaks, you won't know what caused it.

| Session | Who | What is on |
| --- | --- | --- |
| [Solo check](#1-solo-check) | One player | The three mods by other authors, then Border War, then the Game 1 set |
| [Game 1](#4-game-1-the-core) | Both | The map, food and wagons, medics, forts, the Commander, weaker barbarians, unit changes |
| [Game 2](#5-game-2-caravans) | Both | Game 1, plus Trade and Caravans and smarter computer players |
| [Later](#6-later) | Both | The late game rules and Policy Card Values |

**The quickest way to try the new rules is [Border War](#test-the-rules-quickly-border-war)**, a small map where both sides start with the new units. To look up one feature, go to [Check every feature](#7-check-every-feature).

## 1. Solo check

One player does this first, so the other doesn't wait around. Allow about an hour.

1. Run the install line in the next section.
2. Follow [First game session](testing.md#first-game-session). It checks that the game loads the three mods by other authors, with ours turned off.
3. Play the first turns of [Border War](#test-the-rules-quickly-border-war) alone. Check that the Commander looks like Horsemen and the Supply Wagon like a Trader. If either shows as Warriors or as nothing, note it. The unit may still work.
4. Set up a single-player game with the [Game 1](#4-game-1-the-core) mods and options. Play 10 turns, save, quit to the desktop and load the save.

If the game doesn't start or an option is missing, stop there and [report it](#what-to-write-down).

## 2. Install

Both players run the same line on the same day. It installs everything: the three mods by other authors and our own six.

1. Quit the game. Press Command and Space, type `Terminal`, press Return.
2. Paste this and press Return:

```bash
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash
```

3. Compare the match code it prints. It must be the same on both Macs, and it covers every mod. If it differs, both run the line again.

Run the same line to update. If one of our mods breaks a game, the [base line](../README.md#play-with-our-new-rules) takes ours out and keeps the other three. The [uninstall line](../README.md#uninstall) removes everything.

If the game reads the other `Mods` folder, see [First game session](testing.md#first-game-session).

## 3. Find the options

**Turn on the mods.** In the main menu, open **Additional Content**, then **Mods**. Enable the mods listed for your game and disable the rest, the same on both Macs.

**Set the options.** Warfare and Economy adds four lines to the game's setup screen, each with a menu that says **On** or **Off**. Sharper AI adds six more. Only the host sets them.

1. The host opens **Multiplayer**, picks internet play and creates a game. The setup screen opens. It is where you also pick the map and game speed.
2. Set the ruleset to **Gathering Storm**.
3. Scroll the main list of game options to the end, below entries like game speed and city-states. Our lines have the names in the tables below, such as **Army Logistics** or **Combat**. Hover over a name to read what it does.
4. Set them as listed for your game, then confirm the settings and invite your friend.
5. In the lobby, both players read through **Game Summary** and check that the options match. The host can go back with **Game Setup**.

If the lines are missing, the mod isn't enabled or didn't load. In single-player the same lines are under **Create Game**, then **Advanced Setup**.

These steps come from reading a published copy of the lobby's code. If a button has another name in your game, please correct it here.

## Test the rules quickly: Border War

Border War is a small fixed map, the same for both sides. You start 12 tiles apart in the Medieval Era, each with a Commander, Supply Wagons, a Medic, an engineer, a small army and 2,000 gold. You can try most of the war rules in about ten turns, alone or together.

1. **Enable:** Better Balanced Game, Better Balanced Maps, Better Report Screen, Warfare and Economy (draft), and Border War (play test scenario). Turn Two Player Preset off, because it sets up five players and this map holds two.
2. **Set up:** Gathering Storm rules, map **Border War (play test)**, two players. Check that the start era says **Medieval**.
3. **Options:** leave the four warfare options on. That suits a quick look at each rule.
4. **Play:** the [scenario's page](../drafts/BorderWar/README.md) has a plan for the first turns and says where on the map to try each rule.

For airlift, radar, corps and armies, set the start era to **Information**.

It doesn't cover Sharper AI, the Rivals map or the lobby preset, and it isn't a balanced game. Use Game 1 and Game 2 to judge whether the rules are fun.

![The Border War map](border-war-map.png)

## 4. Game 1: the core

**Mods to enable:** Better Balanced Game, Better Balanced Maps, Better Report Screen, Two Player Preset, Rivals 1v1 Map, Warfare and Economy (draft).

**Setup:** map **Rivals (1v1)**, size **Small**, two humans and three computer players, **Online** speed, Barbarian Tribes **Standard**, all game modes off. The preset should fill in most of this except the map.

| Option | Game 1 | What it covers |
| --- | --- | --- |
| Army Logistics | **On** | Food and Supply Wagons, medics, forts and engineers, the Commander, pontoon bridges |
| Combat | **On** | Flanking, Scouts, Spearmen, cavalry, siege, barbarians |
| Trade and Caravans | **Off** | War Caravans, ore by caravan, pillaging for health or gold, plunder |
| Late Game | **Off** | Airlift, radar, earlier corps and armies |

**Around turn 20, stop and test the connection.** Save, both leave, load the save and play on. Then one player disconnects and rejoins. If the game reports that you are out of sync, follow [If the game desyncs](testing.md#if-the-game-desyncs), then start again with our own mods turned off.

**Watch for:**

- Does the map feel fair, and do the three passes give you real choices?
- From the Classical Era, does a unit in unowned land, and one deep in enemy territory, show **Hungry** and -5 in the combat preview? Does that go away next to a farm or a wagon, and in your own land?
- Do your units stay fed in the land of an ally, and of a city-state you are suzerain of? They should, but we can't tell from the files.
- Does a farm still feed units after it is pillaged? We expect so, but can't tell from the files.
- Can invasions still succeed, or does hunger make defending too easy? Is exploring still fun? Is a wagon worth 1 population?
- Try to capture a wagon. Does it feed your units afterwards?
- Are Medics worth 110 production, and do they arrive in time to matter?
- Walk a combat unit onto an enemy Medic that stands alone. Does it change sides, or is it destroyed?
- Does the Commander look like Horsemen, and does its strength rise as you learn new technologies? Is +3 noticeable without being decisive?
- Does reaching a barbarian camp give exactly one infantry unit per era, also after loading a save?
- Does anyone build forts? Does the combat preview show the cavalry and siege effects when you hover over a unit in one?
- Are cheap Spearmen too good in the first 30 turns?
- Are barbarians still a threat, or too easy now? Note when their Archers and Swordsmen first appear. If they never do, tell us.

## 5. Game 2: caravans

Play this once Game 1 has passed its save and rejoin test.

**Add the mod** Sharper AI, and leave its options as they are. **Turn on** Trade and Caravans. Keep the rest as in Game 1.

**Test the ore rule first, solo.** It is the least certain part. Improve a strategic resource in a city 10 or more tiles from your capital. It should send nothing. Then send a Trader built in the capital there. It should send 6 a turn while the Trader is within 3 tiles. If nothing changes, tell whoever maintains this package. That rule can be taken out while the rest of the option stays.

**Watch for:**

- Is it worth settling far away and protecting the route?
- Does cutting your rival's caravan hurt enough to be worth it?
- Does the 15% production loss feel unfair before your routes are running?
- Does pillaging pay? Farms and pastures give health, mines and quarries give gold.
- Do computer players trade sensibly, and attack when you are weak?
- Repeat the save and rejoin test. These rules treat humans and computers differently, so a dropped player is the likeliest cause of a desync.

## 6. Later

- Turn on **Late Game**: airlift, radar, and earlier corps and armies. **These three and the pontoon bridges are on trial**, so note whether each is worth having.
- Enable the mod Policy Card Values, which shows what a policy is worth when you hover over its card.

## 7. Check every feature

The fastest check for each thing we built, for one player alone unless it says otherwise. [Border War](#test-the-rules-quickly-border-war) sets up most of the warfare rules for you. **In any other game, start late for late rules:** in a solo game's Advanced Setup, set the start era to the one named here.

### Mods

Turn each on under **Additional Content**, then **Mods**.

| Mod | What to look for |
| --- | --- |
| Two Player Preset | Create an online game and press **Restore Defaults**. It shows five players, Small, Dynamic turns, Barbarian Tribes on Standard, no Diplomatic victory and a 250 turn limit |
| Rivals 1v1 Map | Pick **Rivals (1v1)** as the map. It loads, and you find mountains with three passes between you and your rival. **Front Direction** picks which way you face each other |
| Policy Card Values | Needs Better Report Screen. Hover over a policy card: the tooltip adds a line such as "Worth now: +12 Gold" |
| Sharper AI | Adds the six options in the next table |
| Border War (play test scenario) | Pick **Border War (play test)** as the map. It offers one size and sets the Medieval start |

### Sharper AI options

All are on by default. These are tendencies, so judge them over a whole game.

| Option | What to look for |
| --- | --- |
| Stronger Basics | Computer players settle faster, and bring siege units against walls |
| Air Power | From the Modern Era, they build aircraft and anti-air units |
| Active Scouting | You meet more of their scouts and spies |
| Fair Diplomacy | On first contact, no "first impression" bonus or penalty. They offer and accept reasonable trades |
| Opportunistic Attacks | They go for a border city you left empty, and avoid a garrisoned one |
| Nuclear Weapons | On **Build Only**, they build nuclear weapons and never launch. **Retaliation** is unproven |

### Warfare and Economy rules

The option in the first column turns its whole group on or off. All four start on.

| Option | Rule | Start era | What to look for |
| --- | --- | --- | --- |
| Army Logistics | Food Supply | Classical | A unit in unowned or enemy land shows Hungry and -5. Next to a farm or Supply Wagon it doesn't. A Scout never does |
| Army Logistics | Field Medics | Classical | Medics unlock at Military Training. A resting unit heals 5 more next to one, 10 more on its tile. An enemy who walks onto a Medic standing alone captures it, or at worst destroys it |
| Army Logistics | Early Forts and Engineers | Classical | With Engineering: Armory, then Military Engineer, then a fort outside your borders |
| Army Logistics | Commander | Classical | Train one at an Armory. Units within 2 tiles show +3. Reaching a barbarian camp gives an infantry unit at your nearest city |
| Army Logistics | Pontoon Bridges | Medieval | After Military Engineering, an engineer builds a bridge on a coast or lake tile. Land units next to it embark without extra movement. It has no model of its own yet |
| Combat | Stronger Flanking | Classical | After Military Tradition, a melee attack shows 3 in the combat preview for each other friendly unit next to the target |
| Combat | Sharp-eyed Scouts | Ancient | A Scout sees 3 tiles |
| Combat | Weaker Barbarians | Ancient | The combat preview against a barbarian shows +5 for a Warrior, and +5 twice for a Scout |
| Combat | Cheap Spearmen | Ancient | Spearmen cost 50 at Standard speed. Online speed halves production costs |
| Combat | Cavalry Raids | Classical | Hover a Horseman over a city: -5 |
| Combat | Siege Breaks Forts | Classical | Hover a Catapult over a unit in a fort: the preview shows -17 for the defender |
| Trade and Caravans | Pillage for Health or Gold | Any | A pasture gives health, a quarry gives gold |
| Trade and Caravans | Caravans Haul Ore | Any | A mine in a distant city sends 0. With a Trader from your capital within 3 tiles, it sends 6 a turn |
| Trade and Caravans | War Caravans | Any | A route to a distant city shows production at both ends. Traders cost half |
| Trade and Caravans | Commerce Raiding | Any | Plundering a trade route pays 50% more, or 100% more for light cavalry and raiding ships |
| Late Game | Early Corps and Armies | Renaissance | Corps form after Exploration, armies after Scorched Earth |
| Late Game | Radar | Modern | After Radio, warships, carriers and anti-air units see 2 tiles further |
| Late Game | Airlift with Advanced Flight | Modern | After Advanced Flight, with an Airport in two cities, a unit can airlift before you have Rapid Deployment |

## 8. Discussed, but not in this test

| Idea | Why it is out |
| --- | --- |
| Two combat units on one tile | Needs scripts and changes the interface, with a high risk of desyncs. Early Corps and Armies is the safe version |
| Radar markers for hidden ships and aircraft | Needs a script. Radar's longer sight is in |
| Naval blockade | Needs a script |
| Computer players that launch nukes only after being nuked | An exact rule needs a script. Build Only is the default |
| Pillaging the same tile twice, or choosing health or gold each time | Needs a script. The tile decides instead |
| Medics with a limited number of heals | Needs a script. Cost and short range limit them instead |
| Faster caravans | The game fixes their pace. They are cheaper instead, with shorter minimum routes |
| Health from plundering a caravan | The game's data has no such reward. Pillaging a farm gives health |
| Converting the barbarians at a camp | The game ties that to religious units. The Commander gets a recruit at your nearest city instead |
| Engineers that build rams and siege towers from the woods | Parked. The rule is written, and nothing loads it |
| Medics that share their unit's damage | Needs a script. An enemy can capture an unguarded Medic instead |
| Bridges that units walk across | The game ties that to one wonder. Units still embark |
| Winning by taking the rival's capital | You decided it isn't needed yet |
| Extended Policy Cards | Steam only, without a license. Policy Card Values replaces it |
| City Lights | Planned for after a full game works |
| One switch for everything | The goal, once the separate rules are proven |

## What to write down

Tell whoever maintains this package, or open an [issue](https://github.com/dringness/CivVI/issues):

- Which game it was, the turn, and which options were on
- What you expected and what happened
- For a rule that felt wrong: too strong, too weak or confusing
- One thing to change before the next game

The repository is public, so describe log lines instead of attaching log files. Contributors record results in [`drafts/README.md`](../drafts/README.md). The full checklists are in the [warfare draft's README](../drafts/WarfareEconomyDraft/README.md#check-in-the-game) and the [plans](plans).
