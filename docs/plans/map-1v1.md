# Rivals: a 1v1 map type

Status on 2026-12-27: version 0.2 is written and passes tests outside the game. It is a draft that the players have not reviewed, and it has not been loaded in Civilization VI. The mod is in `drafts/Rivals1v1`.

Rivals builds a new world every game and mirrors it exactly, left to right. Both players get the same land, rivers, resources and neighbors, so the map never decides the winner. The intended setup is a Small map with two humans, three computer players and nine city-states.

## Waterways, the main layout

Rivals is a map type: it generates a different world every game. Waterways is the default and is built for war between two humans. What changes from game to game: the course, width and slant of both waterways, the number and position of rivers and lakes, the mountain passes, the bridge spots, where everyone starts, terrain and resources.

![Six example Waterways maps](map-1v1-previews.png)

What stays true in every game:

- **Two waterways, open from ocean to ocean.** They run east to west and cut the land into three bands. Most of their length is 3 to 5 tiles wide.
- **A land front from turn 1.** Both humans share the middle band, 28 to 35 tiles apart on foot on a Small map. That is far enough to survive an early rush and close enough to fight early.
- **At least two land passes** between the humans, about four on average. Mountains, rivers and lakes separate them.
- **Naval flanks.** Ships can sail past the whole front on both sides and reach lakes behind it. Capitals sit at least 4 tiles from open water.
- **Smaller rivers, 2 to 3 tiles wide, with 4 to 7 lakes.** In the middle band they end in a lake, so they squeeze the front and never cut it. In the outer bands they join a waterway to the ocean.
- **Oil, aluminum and uranium at the front and across the water.** Horses, iron, niter and coal are safe at home. Late wars have to be fought for.
- **The outer bands hold the computer players and open land.** They are the second and third fronts, reached by sea or bridge.

### Why the waterways run beside the front

Land units cannot cross water before Shipbuilding. A waterway between the humans would mean no land war until then, and a contested landing afterwards. Running both waterways alongside the front keeps every waterway open to ships and gives armies a front from the start.

### Bridge spots

Each waterway has two mirrored pairs of narrows, one tile wide. The water tile is shallow and empty, and both banks are flat, with no cliffs or resources. They suit a bridge built by a Military Engineer, which the warfare plan covers. The map works without that feature.

### Costs of this design

- Computer players attack poorly across water, so expect few invasions from them. They act as trade partners, prizes and allies. The lone one gets a city-state on its own land in most games.
- A single warship can block a one-tile narrows.
- Borders apply to water, so a rival's city beside a waterway can close it to ships in peacetime.

## Other layouts

The host can also pick one of these, or Random. A Duel map is too small for Waterways and uses Frontier.

| Layout | Shape | Favors | Walk between capitals on Small |
| --- | --- | --- | --- |
| Frontier | One continent with a broken mountain range on the border | Armies | 28 to 40 tiles |
| Inland Sea | A sea between the players, with land around both ends | Mixed forces | 39 to 45 tiles |
| Twin Shores | Two landmasses, two land bridges, a channel open to the ocean | Navies and aircraft | 28 to 41 tiles |

## Fairness rules

- **Mirror.** Terrain, rivers, cliffs, resources, villages and flood-prone coast match tile for tile.
- **Computer players.** Two sit in a mirrored pair, one near each human. The third sits on the center line, equally far from both. On Waterways they start across the water; on the other layouts they share connected land with the humans.
- **City-states.** They come in mirrored pairs, matched by kind (scientific, trade and so on) where the lobby's mix allows. An odd one goes on the center line.
- **Natural wonders.** Each exists once, so up to two go on the center line. Some maps have none.
- **Sides.** Which human gets which side is random.

## What each human always gets

- A capital on plains hills beside a river
- Two luxuries within 4 tiles, and two more within 10
- Horses and iron within 5 tiles
- Niter and coal within 11 tiles
- Oil, aluminum and uranium: within 16 tiles, or on Waterways at the front, on each human's own side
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

The script ran against a stand-in for the game that rejects unknown calls, using resource and terrain rules from a real game database. That database was a Rise and Fall one, so the Gathering Storm features (volcanoes, geothermal fissures, extra floodplains) were filled in by hand. The stand-in is not in this repository, so a change to the script needs a new one before these checks can be repeated.

| Check | Result |
| --- | --- |
| Waterways: 200 Small maps with 3 computer players and 9 city-states | No problems found |
| Waterways: 100 Standard maps | No problems found |
| Waterways: 160 maps from Duel to Standard, 0 to 7 computer players, 0 to 14 city-states | No problems found |
| Other three layouts: 180 Small maps on this version, 900 on version 0.1 | No problems found |
| Same seed twice, 12 seeds | Identical maps |
| Room on a Small Waterways map, at 3 tiles between cities | At least 100 city sites; 13 or more on each human's side of the middle band |
| Lobby settings inserted into a copy of the real setup database | Accepted |

"No problems" means an exact mirror, every start reachable by land (on Waterways, both humans joined by land), equal walking distances from both humans to the other civs and city-states, and no missing resource. On Waterways it also means both waterways can be sailed end to end and every bridge spot is clear.

## First test in the game

1. Enable Rivals alone with Gathering Storm. Start a solo game on Small and check that the map loads.
2. In `Lua.log`, find the line starting `RIVALS audit`. It should say `mirror mismatches 0`.
3. Repeat with Better Balanced Game and Better Balanced Maps enabled.
4. Start an online game between the two Macs. Both players compare the terrain around their capitals, then play 20 turns, save and reload.

## Later ideas

- Nudge the land near each capital toward that civ's preferred terrain, by equal amounts
- A layout with separate islands. Computer players cope badly without connected land, so it would suit games with few of them
