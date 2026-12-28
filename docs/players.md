# Player guide

How to play with our rules: getting ready, your first games, every rule in brief, and help. For the same rules with pictures and boards to try them on, open the [interactive guide](../README.md#learn-the-rules).

**Nobody has loaded our mods in the game yet, so expect problems.** The numbers come from the mods' files.

## Before every game

1. Both run the [install line](../README.md#install-or-update) and compare match codes. If they differ, both run it again. The code doesn't cover which mods are switched on, or the version of the game itself.
2. In the main menu, open **Additional Content**, then **Mods**. Enable the same mods on both Macs and disable the rest.
3. Create the game with **Gathering Storm** rules. Our options are at the end of the main list on the setup screen, below game speed and city-states. Only the host sets them. In single-player they are under **Create Game**, then **Advanced Setup**.
4. Set **Barbarian Tribes** to **Standard**. The default in Better Balanced Game 7.5.1 can knock the two games out of sync after you load a save or rejoin.
5. Don't pick **Seondeok**. One group reported that online games would not start with her.
6. Leave other map mods off.
7. In the lobby, both read through **Game Summary** and check that the options match.

If our options are missing, the mod isn't enabled or didn't load.

## The options

Four options cover our rules of war and trade. All start on. In the end they become one switch.

| Option | What it covers |
| --- | --- |
| **Army Logistics** | Food and Supply Wagons, Medics, forts and engineers, the Commander, pontoon bridges |
| **Combat** | Flanking, Scouts, Spearmen, cavalry, siege, barbarians |
| **Trade and Caravans** | War Caravans, ore by caravan, pillaging, plunder |
| **Late Game** | Airlift, radar, earlier corps and armies |

Sharper AI adds six more for the computer players. Leave them as they are.

## Your first games

Start small. If everything is on and something breaks, you won't know what caused it.

### 1. Solo check

One player does this first. Allow about an hour.

1. Enable only Better Balanced Game, Better Balanced Maps and Better Report Screen. Play 10 turns, save, quit to the desktop and load the save. If the mods don't show up at all, see [Help](#help).
2. Play the first turns of Border War, below. The Commander should look like Horsemen and the Supply Wagon like a Trader.
3. Set up Game 1 as a single-player game. Time how long the Rivals map takes to load. Finding a fair map took about 5 seconds on average outside the game, and 37 at worst. Play 10 turns, save, quit and load.

**Border War** is a small fixed map with the same land for both sides. You start 12 tiles apart in the Medieval Era with an army, a Commander, Supply Wagons, a Medic, an engineer and 2,000 gold. You can try most of the war rules in about ten turns, alone or together.

- **Enable:** the three mods above, Warfare and Economy, and Border War. Turn Two Player Preset off, because it sets up five players.
- **Set up:** map **Border War (play test)**, two players, all four options on. The start era should say **Medieval**. Choose **Information** instead to try airlift, radar, corps and armies.
- **Turn 1:** found your capital. Send the other Settler, escorted, to the far city site 10 tiles away. It is a hill beside a small lake, north for the west player and south for the east player. Send the Commander to the barbarian camp 6 tiles behind you.
- **Turns 2 and 3:** stop the Commander next to the camp. A Swordsman should appear in your capital.
- **Turns 3 to 5:** march on your rival with a wagon and declare war.
- **Turns 5 and 6:** found the far city and send it a Trader from your capital.
- If the map does not load, set **Ready-made Tiles** to Off.

![The Border War map. West and east are the same land turned around](../images/border-war.png)

### 2. Game 1, online: the core

- **Mods:** the three above, Two Player Preset, Rivals 1v1 Map, Warfare and Economy.
- **Setup:** map **Rivals (1v1)**, size **Small**, two humans and three computer players, **Online** speed, all game modes off. **Restore Defaults** fills in most of this.
- **Options:** Army Logistics and Combat **on**. Trade and Caravans and Late Game **off**.

**Around turn 20, test the connection.** Save, both leave, load the save and play on. Then one player disconnects and rejoins.

Watch for:

- Does the map feel fair, and do the three passes give you real choices?
- Does hunger make defending too easy? Is a wagon worth 1 population?
- Do your units stay fed in the land of an ally, and of a city-state you are suzerain of? Does a pillaged farm still feed them?
- When you walk onto an enemy Medic standing alone, does it change sides or die?
- Is the Commander's +3 noticeable without being decisive?
- Are barbarians still a threat? Are cheap Spearmen too good early?

### 3. Game 2, online: caravans

Play this once Game 1 has passed its save and rejoin test. Add the mod Sharper AI and turn **Trade and Caravans** on.

**Test the ore rule first, solo.** It is the least certain part. A mine in a city 10 or more tiles from your capital should send nothing. While a Trader built in the capital is within 3 tiles of that city, it should send 6 a turn.

Watch for:

- Is it worth settling far away and protecting the route? Does cutting your rival's caravan hurt enough?
- Does the 15% production loss feel unfair before your routes are running?
- Do computer players trade sensibly, and attack when you are weak?
- Repeat the save and rejoin test.

### 4. Later

Turn on **Late Game**, and enable the mod Policy Card Values. Airlift, radar, earlier corps and armies, and pontoon bridges are on trial, so note whether each is worth having.

### What to write down

Open an [issue](https://github.com/dringness/CivVI/issues) or tell whoever maintains this package: which game and turn, which options were on, what you expected and what happened. For a rule that felt wrong, say whether it was too strong, too weak or confusing. The repository is public, so describe log lines instead of attaching log files.

## The rules

Production costs are for Standard speed. On Online speed they are half.

### The map

- You and your rival share one landmass, about 29 to 36 tiles apart. One computer player lives there too, equally far from you both.
- A mountain range crosses the middle, with three ways through: an open pass 6 to 7 tiles wide, a one-tile pass that is easy to defend, and a shore pass that ships can reach.
- Two waterways run from ocean to ocean on either side of the land, so watch your flanks.
- Each of you has two thin inland rivers, full of fish. Ships can sail up them, and one runs towards the front beside your army's path.
- Horses and iron are near home. Strategic resources get denser with distance, and the center is richest.

![Six example Rivals maps](../images/rivals-examples.png)

### Food

Once the game reaches the Classical Era, your land units go **hungry** in enemy and neutral land, unless they are on or next to a **Farm** or a **Supply Wagon**. A hungry unit fights at **-5** and doesn't heal for free.

- **Supply Wagon:** comes with The Wheel and costs 80 production and 1 population. It feeds its own tile and the 6 around it. It can't fight, and **an enemy can capture it and use it**.
- **Neutral land** is unowned land, and the land of anyone you are at peace with. Unowned land has almost no farms, so bring a wagon.
- **Never hungry:** units in your own land, Scouts and other recon units, units at sea, computer players and barbarians. The land of allies, and of city-states you are suzerain of, should be safe too.
- **A fort outside your borders needs a wagon.** Hunger's -5 outweighs the fort's +4.

### Medics

They come with the **Military Training** civic and cost 110 production. Link one to a unit so they move together. Two don't add up. **An enemy can capture a Medic that stands alone**, or at worst destroys it.

| A resting unit heals each turn | Hungry | Fed, enemy land | Fed, neutral land |
| --- | --- | --- | --- |
| No Medic | 0 | 5 | 10 |
| Next to a Medic | 5 | 10 | 15 |
| On the Medic's tile | 10 | 15 | 20 |

A Medic heals 10 more once you have Military Science.

### The Commander

- Train one in a city with an Armory. It costs about 250 production in the Classical Era, and more later.
- It fights like the light cavalry of your era and grows with your technology. It needs no upgrades and no horses. Spearmen beat it.
- Your land units within 2 tiles get **+3**, which cuts hunger from -5 to -2. The Commander gets no +3 itself. Two don't add up, and a Great General's +5 replaces it.
- The first time each era that it stands next to a **barbarian camp**, a free infantry unit appears at your nearest city.

### Forts and bridges

- With **Engineering** you can build an Armory, then Military Engineers, then forts. An engineer builds three.
- Forts can stand outside your borders, on flat land or hills, but not in woods or rainforest.
- With Military Engineering, engineers can also build pontoon bridges on coast and lake tiles. Land units next to one embark without extra movement. Bridges have no model yet, so they may be invisible.

### Units

| Unit | What changed |
| --- | --- |
| Scouts | See 3 tiles, up from 2 |
| Spearmen | Cost 50 production, down from 65 |
| Cavalry | 5 weaker when attacking cities, encampments and units in forts |
| Siege units | Hit units in forts at full strength, without the usual -17 against units |
| Melee attackers | Flanking gives 3 strength for each other friendly unit next to the target, up from 2. Needs Military Tradition |

### Barbarians

- Every unit fights them at **+5**, which cancels hunger. Scouts and other recon units get **+10**, so a Scout is an even match for a barbarian Warrior.
- They learn a technology only when **every** major civilization knows it. The slowest player sets their pace.
- Their Spearmen, galleys and mounted raiders still come early, and they attack cities at full strength.

### Trade and caravans

A **distant city** is 10 or more tiles from your capital.

- **Trade with your distant cities.** Each route pays production at both ends, and more if the distant city has improved strategic resources.
- **Ore needs a caravan.** Mines in a distant city send nothing home by themselves. Each sends 6 a turn while a Trader **built in your capital** is within 3 tiles of that city.
- Every city except the capital makes 15% less production, from the Classical Era and 5 population. A route to a distant city is meant to pay back more than that.
- Traders cost half as much, and you get 3 extra routes over the game. They can no longer move to another city.
- Plundering pays 50% more, or 100% more for light cavalry and raiding ships.
- **Pillaging** farms, pastures, camps, plantations or fishing boats gives **health**. Any other tile improvement gives **gold**. Districts work as before.

### Late game

- Corps and fleets come with Exploration, armies and armadas with Scorched Earth.
- With Radio, large warships, carriers and anti-air units see 2 tiles further.
- With Advanced Flight, units can airlift between two cities that each have an Airport.

### Computer players

They start neutral toward both of you, trade more often, settle and scout faster, and go for cities you leave empty. Friendship and then an alliance are within reach if you court one: a delegation, an embassy and open borders, then an alliance soon after Civil Service. By default they build nuclear weapons and plan no launches.

Taking your rival's capital doesn't end the game.

## Help

**If one of our mods breaks a game,** this line takes all of ours out and keeps the other three. Both players run it. The normal install line puts ours back.

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- base
```

**To check that your files are undamaged:**

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- check
```

- **"Could not find Civilization VI":** start the game once, quit it, and run the line again.
- **"does not seem to be installed":** old saves and settings stay behind when the game is removed. The mods are ready for when you install the game.
- **"You also have a Steam Workshop copy":** unsubscribe from that mod on Steam so only one copy loads.
- **The mods don't show up in the game:** it may read another Mods folder. Quit the game, uninstall with the line below, then install into the other folder:

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- --mods-dir "$HOME/Library/Application Support/Sid Meier's Civilization VI/Mods"
```

- **The two games go out of sync:** write down the turn and what each player had just done. Copy the `Logs` folder on both Macs before you restart. Compare match codes, then try again without our mods.
- **The game misbehaves in the reports or government screen:** turn Policy Card Values off first, then Better Report Screen.
- **Where are my backups?** In `CivVI-2P-installer/backups`, beside the Mods folder. The installer never touches your saves.

### Uninstall

Quit the game, then run:

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- uninstall
```

This removes only what the package installed. If a mod with the same folder name was there before, it is put back.

## Credits

The package builds on three mods by other people, installed unmodified from their authors' own repositories:

- [Better Balanced Game](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame) 7.5.1 rebalances civs, units, wonders and policies. MIT license.
- [Better Balanced Maps](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts) 1.40.1 brings fair starting positions and more map types. Apache 2.0 license.
- [Better Report Screen](https://github.com/Infixo/Civ6-Better-Report-Screen) 7.0, by Infixo, gives clearer reports and the numbers behind Policy Card Values. It has no license, so this repository holds no copy.

The interactive guide includes the [Barlow](https://github.com/jpt/barlow) typeface, under the [SIL Open Font License](../licenses/Barlow-OFL.txt).
