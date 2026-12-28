# CivVI for two players

**A Civilization VI overhaul for two rivals playing online.** You share one continent with a mountain range between you and three ways through it. Armies need food, caravans carry the iron home, and the computer player between you can side with either of you. New map, new units, new rules of war, one line to install.

![A generated Rivals map: two capitals, three passes, inland rivers, two waterways and a buffer state between you](images/rivals-map.png)

> **New and untested in the game.** Our mods have passed checks outside Civilization VI, and nobody has loaded them in the game yet.

## What we built

- **Rivals, a new world every game.** Our own map type for a war between two people, measured so that neither side starts ahead. An open pass, a one-tile pass and a shore pass lead through the mountains, rivers bring ships inland, and the center is the richest land of all.
- **Armies that need food.** From the Classical Era they go hungry outside friendly land unless a farm or a Supply Wagon is close. Wagons can be stolen.
- **War Caravans.** Trade makes your distant cities strong, and their iron and oil reach you only by caravan. Guard yours and hunt your rival's.
- **New ways to fight.** Train a Commander, bring Field Medics, build forts outside your borders, and pillage for health or gold.
- **A job for every unit.** Forts stop cavalry, siege breaks forts, and cavalry runs down siege in the open. Scouts see further and can take on barbarians.
- **Computer players worth courting.** They expand, scout and trade more, start neutral toward both of you, and strike when you leave a city open.
- **Tools for the two of you.** Lobby settings filled in for two rivals, the worth of each policy card when you hover over it, and a small test map to try the war rules in about ten turns.

It all stands on three excellent mods by other people, installed unmodified: Better Balanced Game, Better Balanced Maps and Better Report Screen. See the [credits](docs/players.md#credits).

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
