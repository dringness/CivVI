<p align="center"><img src="images/crest.png" width="220" alt="Our cast gold crest: a shield with two mountain peaks over crossed swords, with the words OPTIMIZED and 2026 and the initials DR and SR"></p>

# CivVI for two players

**A Civilization VI overhaul for two rivals playing online.** You share one continent with a mountain range between you and three ways through it. New map, new units, new rules of war, one line to install.

**Supply your armies. Connect your cities. Raid theirs.**

![A generated Rivals map: two capitals, three passes, inland rivers, two waterways and a buffer state between you](images/rivals-map.png)

> **What has been played so far.** Supply, the Commander, forts and the new units work in games on one Mac. The Rivals map hasn't loaded in the game since its last fix, and nobody has played online with these mods yet. For your first online game, follow [these steps](docs/players.md#2-your-first-online-game).

## What we built

- **Rivals, a new world every game.** Our own map type for a war between two people, measured so that neither side starts ahead. An open pass, a one-tile pass and a shore pass lead through the mountains, rivers bring ships inland, and the center is the richest land of all.
- **Supply, the one big rule.** Outside your own land, a supplied army fights at +3. Cut off, it fights at -10 and can't heal. Supply comes from something close by: a Supply Column, a friendly boat, or a fort or airstrip your troops hold. Break your rival's supply and you break the invasion.
- **War Caravans.** A trade route between two of your own cities pays production by distance. The further apart they are, the more it pays, and the more there is for your rival to raid.
- **Ambushes.** Foot soldiers from before gunpowder see only 1 tile, and infantry in the woods stays hidden until an enemy is next to it. Send Scouts ahead, or walk into a trap.
- **Raids and forward bases.** Kills in the field pay science and culture, and pillaging takes less time, so riders can burn a tile and get away. One Builder charge raises a fort far from home. You can fight from early on without needing to take a city.
- **The Militia.** Turn a citizen into a guard. It takes 2 to 3 turns to train and is weak, but no enemy can pillage next to it, so a quiet frontier costs you people instead of soldiers.
- **New ways to fight.** Merge units into corps and armies early, lead with a Commander who can win over barbarians, bring Field Medics, and keep a garrison supplied in every city you capture.
- **A job for every unit.** Light cavalry needs supply only in enemy land, so it roams the middle and hunts Supply Columns and caravans. Spears hit cavalry harder than before, forts slow it down, siege breaks forts, and Scouts see the furthest, spot hidden troops and can take on barbarians.
- **Spies and hired armies.** Spies arrive in the Medieval Era, and a skilled one is far more likely to succeed, though a capital is a hard target. The suzerain of a city-state hires its army for about half the gold. The World Congress is gone, so no votes interrupt the war.
- **Computer players worth courting.** They expand, scout and trade more, start neutral toward both of you, and strike when you leave a city open.
- **Tools for the two of you.** Lobby settings filled in for two rivals, the worth of each policy card when you hover over it, and a small test map, Border War, to try the war rules in about ten turns.

## What the other mods do

Our work stands on three excellent mods by other people. The install line fetches them from their authors, unmodified. Where ours and theirs change the same thing, such as Medics or forts, ours is meant to win.

### Better Balanced Game: the fair rulebook

Made for competitive multiplayer, it changes numbers and abilities across the whole game so that more choices are worth making. What you will notice first:

- **Civs and leaders:** most have reworked abilities, units or buildings, so read yours again before you pick.
- **No luck in combat:** units of the same strengths always do the same damage. The normal game adds a random amount.
- **Clearer counters:** swordsmen and other melee units get +10 against spearmen and pikes, up from +5. Heavy cavalry gets +3 against melee units. Siege units get +5 against cities.
- **Safer starts:** Warriors, Archers and most other early units attack cities at -5 until you reach the Classical Era. Tribal villages hold back their biggest gifts, a free technology or governor title, until later.
- **Digging in is instant:** a fortified unit gets its full bonus at once, +4 instead of +3 growing to +6.
- **Economy:** policies, governors, governments, religions, wonders and city-states are rebalanced. Districts, Workshops and Factories have new prices.
- **Late game:** aircraft are 5 weaker, nuclear weapons cost at least half as much again, and mobile anti-air is stronger.

It also adds the **Barbarian Tribes** and victory settings you see when you create a game.

### Better Balanced Maps: the fair start

- **Starting positions:** it checks that each player has good land, enough room for more cities and terrain that suits their civ.
- **Maps:** it applies this to the game's usual map types and adds new ones: Pangaea Ultima, Rich Highlands and Rich Riverlands.
- **Options:** you can set the distance between players, mountains, strategic resources and more.
- **Natural wonders:** it adds about 20 new ones.

**You don't need it for Rivals or Border War, so leave it off there.** Both maps place the players and their resources themselves. On Rivals it would only add the natural wonders. Turn it on when you want a different map. We haven't yet started a game with it and our mods together.

### Better Report Screen: the numbers

It replaces the game's Reports screen and changes no rules. You can see:

- where each city's yields come from, with its housing, amenities and power
- every unit in one list, which you can upgrade from there
- what each policy card and city-state is worth to you right now
- your trade deals and resources

Our policy card hover uses its math.

Versions, licenses and links are in the [credits](docs/players.md#credits).

## Install or update

You both need Civilization VI on Steam for Mac, with Rise and Fall and Gathering Storm. You don't need the Steam Workshop.

1. Start Civilization VI once so it creates its folders, then quit it.
2. Press Command and Space, type `Terminal`, press Return.
3. Paste this line and press Return. The first run downloads about 175 MB and needs about 1.2 GB of free space while it works.

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash
```

It ends with a match code such as `1A2B-3C4D`. The same code on both Macs means you have identical mods. Run the same line again to update.

Then read [Before every game](docs/players.md#before-every-game). To remove everything, see [Uninstall](docs/players.md#uninstall).

## Learn the rules

- **[Player guide](docs/players.md):** how to play your first games, every rule on a page, and what to do if something goes wrong.
- **Interactive guide:** the same rules with pictures and small boards to play with. This line saves it to your Desktop and opens it in your browser:

```
curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/docs/game-guide.html -o ~/Desktop/game-guide.html && open ~/Desktop/game-guide.html
```

It is one file and needs no internet connection, so you can also send it to your phone.

## Help build it

**[AGENTS.md](AGENTS.md)** has everything for contributors and their coding agents: the rules, what is decided, what to do next and how to test.
