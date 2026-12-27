# Rivals: a 1v1 map type

Status on 2026-12-27: a first version is written and passes tests outside the game. It has not been loaded in Civilization VI.

Rivals builds a new world every game and mirrors it exactly, left to right. Both players get the same land, rivers, resources and neighbors, so the map never decides the winner. The intended setup is a Small map with two humans, three computer players and nine city-states.

## Three layouts

![Two example maps for each of the three layouts](map-1v1-previews.png)

The host picks a layout in the lobby or leaves it on Random.

| Layout | Shape | Favors | Walk between capitals on Small |
| --- | --- | --- | --- |
| Frontier | One continent with a broken mountain range on the border | Armies | 28 to 40 tiles |
| Inland Sea | A sea between the players, with land around both ends | Mixed forces | 39 to 45 tiles |
| Twin Shores | Two landmasses, two land bridges, a channel open to the ocean | Navies and aircraft | 28 to 41 tiles |

## Fairness rules

- **Mirror.** Terrain, rivers, cliffs, resources, villages and flood-prone coast match tile for tile.
- **Computer players.** Two sit in a mirrored pair, one near each human. The third sits on the center line, equally far from both. All of them share connected land with the humans.
- **City-states.** They come in mirrored pairs, matched by kind (scientific, trade and so on) where the lobby's mix allows. An odd one goes on the center line.
- **Natural wonders.** Each exists once, so up to two go on the center line. Some maps have none.
- **Sides.** Which human gets which side is random.

## What each human always gets

- A capital on plains hills beside a river
- Two luxuries within 4 tiles, and two more within 10
- Horses and iron within 5 tiles
- Niter, coal, oil, aluminum and uranium within 16 tiles
- At least two separate land routes to the rival

The border holds luxury types that neither player has at home, plus extra late-game strategic resources. That is the reason to fight over the middle.

## Trade-offs

- **You can work out where the rival is.** A mirrored map tells both players this equally.
- **Terrain preferences are ignored.** Better Balanced Maps moves some civs toward coast, desert or tundra. Rivals gives both humans the same river start, so civs that depend on special terrain are weaker here.
- **Luck remains in some places.** The leaders of the computer players differ, and floods, eruptions and barbarian camps are decided by the game during play.

## Working with the other mods

- Rivals is a separate mod with its own script and copies no code from Better Balanced Maps. That mod's author asks for permission before modified versions are distributed; this is not one.
- Better Balanced Maps lists other map mods as incompatible. Rivals replaces none of its files, but the two have not been tested together.
- Better Balanced Maps will probably show "This map is not supported by BBM" on turn 1. That only means its start placement is not in use.
- Its extra map options, such as ridges and spawn settings, stay visible in the lobby and do nothing on Rivals.

## Online safety

A [modder's report](https://forums.civfanatics.com/threads/1-0-12-9-possible-cause-of-mp-descync-rng-from-table-sort-in-map-generation.674238) describes how a map script could give two players different maps from the same seed when a sort leaves ties. In Rivals, every sort breaks ties, all randomness comes from the game's own generator, and no functions are used that may round differently between computers.

## Tests so far

The script ran against a stand-in for the game that rejects unknown calls, using resource and terrain rules from a real game database. That database was a Rise and Fall one, so the Gathering Storm features (volcanoes, geothermal fissures, extra floodplains) were filled in by hand.

| Check | Result |
| --- | --- |
| 900 Small maps with 3 computer players and 9 city-states, 300 per layout | No problems found |
| 300 maps from Duel to Standard, 0 to 7 computer players, 0 to 14 city-states | No problems found |
| Same seed twice, 9 seeds | Identical maps |
| Lobby settings inserted into a copy of the real setup database | Accepted |

"No problems" means an exact mirror, every start reachable by land, equal walking distances from both humans to the other civs and city-states, and no missing resource.

## First test in the game

1. Enable Rivals alone with Gathering Storm. Start a solo game on Small and check that the map loads.
2. In `Lua.log`, find the line starting `RIVALS audit`. It should say `mirror mismatches 0`.
3. Repeat with Better Balanced Game and Better Balanced Maps enabled.
4. Start an online game between the two Macs. Both players compare the terrain around their capitals, then play 20 turns, save and reload.

## Later ideas

- Nudge the land near each capital toward that civ's preferred terrain, by equal amounts
- A layout with separate islands. Computer players cope badly without connected land, so it would suit games with few of them
