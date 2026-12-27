# Rivals: a 1v1 map type

Status on 2026-12-27: version 0.3 is written and passes tests outside the game. It has not been loaded in Civilization VI. The mod is in `drafts/Rivals1v1`.

Rivals builds a new world every game for a war between two humans. The two sides look different, but the script measures them against fixed limits and rolls again when a map misses one. The intended setup is a Small map with two humans, three computer players and nine city-states.

![Six example Rivals maps](map-1v1-previews.png)

## What changes every game

- **Direction.** The humans face each other east to west, diagonally, or north to south. The host can pick a direction or leave it on Random.
- **Starts.** Capitals are usually 29 to 36 tiles apart on foot on a Small map, in different parts of the map.
- **Water.** The course, bends and width of both waterways, the smaller rivers and the lakes.
- **Everything on the land.** Coastlines, mountains, passes, climate, resources, city-states and the computer players' positions.

## What stays true

- **Two waterways, open from ocean to ocean.** They are mostly 3 to 5 tiles wide and run on either side of the humans' landmass. Ships can sail past the whole front.
- **A land front from turn 1.** Both humans share one landmass with at least two separate passes between them. Land units cannot cross water before Shipbuilding, so water between the humans would rule out early land war.
- **One computer player on that landmass.** It is equally far from both humans, within one tile on foot, and usually 16 to 22 tiles away. The other two start across the water.
- **Smaller rivers, 2 to 3 tiles wide, with lakes.** Those on the shared landmass end in a lake, so they narrow the front and never cut it.
- **War prizes.** Oil, aluminum and uranium lie towards the front and across the water. Horses, iron, niter and coal are near home.
- **Bridge spots.** At least four one-tile narrows, with a clear shallow water tile and flat banks. They suit a bridge built by a Military Engineer, which the warfare plan covers. The map works without that feature.

## Fairness

Some things are dealt out equally. Others are measured, and a map outside the limits is rolled again, up to 80 times. If none passes, the closest one is used.

| Compared between the two humans | Rule |
| --- | --- |
| Hills, forest and grassland in the two rings around the capital | Identical mix, arranged differently |
| Capital | Plains hills beside a river for both |
| Luxuries and early strategic resources near home | Same types, same distance |
| Other resources | Dealt in pairs of the same type, distances within 1 tile |
| Land within 6 tiles | Within 6 tiles of land, out of 126 |
| Land closer to you than to your rival | Within 5% |
| The same, weighted by quality | Within 6% |
| Hills on that land | Within 15% |
| Room for cities | Within 2 cities |
| Walk to the shared computer player, and to the front | Within 1 tile |
| Distance to the nearest waterway | Within 1 tile |
| Distance to any water ships can use | Within 2 tiles |
| Distance to the nearest bridge spot | Within 3 tiles |
| River tiles at home | Within 8 |
| Other computer players and city-states | Balanced in pairs, distances within 1 or 2 tiles where there is room |

Natural wonders exist once each, so they go where both humans are equally far away.

## Trade-offs

- **Fairness is close, and no longer exact.** The shape of the land can still suit one player's plan better.
- **Terrain preferences are ignored.** Better Balanced Maps moves some civs toward coast, desert or tundra. Rivals gives both humans the same kind of start.
- **The two computer players across the water will rarely invade.** They are trade partners and prizes.
- **A single warship can block a one-tile narrows**, and a rival's borders can close a waterway in peacetime.
- **Luck remains.** Computer leaders, floods, eruptions and barbarian camps are decided by the game.
- **Use Small or Standard.** Duel has no waterways and cannot hold more than a few computer players.
- **Loading may take longer.** Finding a fair map took about 2 seconds on average in the tests and 10 at worst. The time in the game is unknown.

## Working with the other mods

- Rivals is a separate mod with its own script and copies no code from Better Balanced Maps.
- Better Balanced Maps lists other map mods as incompatible. Rivals replaces none of its files, but the two have not been tested together.
- Better Balanced Maps will probably show "This map is not supported by BBM" on turn 1. That only means its start placement is not in use. Its extra map options stay visible in the lobby and do nothing on Rivals.

## Online safety

A [modder's report](https://forums.civfanatics.com/threads/1-0-12-9-possible-cause-of-mp-descync-rng-from-table-sort-in-map-generation.674238) describes how a map script could give two players different maps from the same seed when a sort leaves ties. In Rivals, every sort breaks ties, all randomness comes from the game's own generator, and no functions are used that may round differently between computers. The fairness checks follow the same rules, so both computers reject and accept the same maps.

## Tests so far

The script ran against a stand-in for the game that rejects unknown calls, using rules from a real game database. That database was a Rise and Fall one, so the Gathering Storm features were filled in by hand. A separate program then measured the finished maps. Neither program is in this repository, so a change to the script needs a new test before these checks can be repeated.

| Check | Result |
| --- | --- |
| 280 Small maps, 3 computer players, 9 city-states | No broken maps. One missed a fairness limit slightly |
| 24 Standard maps | No broken maps, all within the limits |
| 60 maps with mixed sizes and player counts | No broken maps. 8 outside the limits, all on Duel or Tiny with 4 or more computer players |
| Same seed twice, 9 seeds | Identical maps |
| Lobby settings inserted into a copy of the real setup database | Accepted |

"Broken" means a start cut off, a waterway closed to ships, a bridge spot blocked, unequal openings, fewer than two land passes, or a missing strategic resource.

## First test in the game

1. Enable Rivals alone with Gathering Storm. Start a solo game on Small, check that the map loads, and note how long it takes.
2. In `Lua.log`, find the lines starting `RIVALS fairness`. Each compares the two sides and ends in `ok`.
3. Repeat with Better Balanced Game and Better Balanced Maps enabled.
4. Start an online game between the two Macs. Compare those log lines, then play 20 turns, save and reload.
