# Rivals: a 1v1 map type

Status on 2026-12-28: version 0.7 is written. It is 0.6, which passed tests outside the game, with the map picture's name corrected. It has not been loaded in Civilization VI. The mod is in `drafts/Rivals1v1`.

Rivals builds a new world every game for a war between two humans. The two sides look different, but the script measures them against fixed limits and rolls again when a map misses one. The intended setup is a Small map with two humans, three computer players and nine city-states.

![Six example Rivals maps](map-1v1-previews.png)

## What changes every game

- **Direction.** The humans face each other east to west, diagonally, or north to south. The host can pick a direction or leave it on Random.
- **Starts.** Capitals are usually 29 to 36 tiles apart on foot on a Small map, in different parts of the map.
- **Water.** The course, bends and width of both waterways, the smaller rivers and the lakes.
- **Everything on the land.** Coastlines, mountains, passes, climate, resources, city-states and the computer players' positions.

## The combat center

![The center of one example map, with its three passes](map-1v1-center.png)

A mountain range crosses the middle, between the two humans and beside the shared computer player's land. Three passes lead through it, and each favors a different army.

| Route | Shape | Favors |
| --- | --- | --- |
| Open pass | 4 to 5 tiles wide, flat, dry and empty, with deposits on either side | Cavalry and large armies. Nowhere to hide |
| Narrow pass | 1 tile wide, with hills or woods in reach on both sides | Defenders, ranged units and forts |
| Shore pass | 2 to 3 tiles wide, beside a waterway | A flank with naval support, and exposed to enemy ships |

- **Every choice costs something.** Against the open pass, the narrow and shore passes add about 2 tiles each to the walk between capitals. Mountain spurs separate the passes, so an army commits before it arrives.
- **The waterways are the wide flanks.** Ships pass the whole front on both sides. In about 60% of maps, troops can also take a long way around behind the computer player.
- **The middle is slightly dry and flat.** About 21% of its land is hills, against 31% elsewhere. Woods are 20% against 31%, and desert is 25% against 4%.
- **Some cover remains.** Each side has an outcrop in front of the passes, and the narrow pass has hills or woods within 2 tiles on both sides.
- **The computer player keeps good land.** No desert lies within 3 tiles of its capital. The open pass is at least 6 tiles away and holds no resources itself. The deposits around it lie at least 5 tiles from that capital, so the computer player needs a second city to reach them. City-states start at least 5 tiles from every pass.
- **The order varies.** The open and narrow passes swap places, and the range, gaps and outcrops differ every game.

## Resources

![Strategic deposits on one example map, and their average density by distance](map-1v1-riches.png)

Strategic resources get denser with distance from the nearest human, in every direction. The center is the richest area of all.

| Distance from the nearest human | Strategic deposits per 100 land tiles |
| --- | --- |
| Home, 0 to 5 tiles | 2.5 |
| 6 to 8 | 2.9 |
| 9 to 12 | 3.1 |
| 13 to 16 | 4.3 |
| 17 or more | 4.7 |
| The center, around the passes | 7.1 |

These are averages over 120 Small maps. The gradient comes from more deposits, because the game sets how much each one yields.

- **The capital is solid.** Each human has horses, iron, two luxuries and at least four bonus resources within the three tiles a capital can work, plus a river.
- **Niter and coal start one city out.** Each human usually has one of each 6 to 10 tiles from the capital.
- **The center holds about 8 deposits.** They are mostly oil, aluminum and uranium, plus iron, niter or coal depending on the game. They are split evenly between the two sides, mostly on flat ground beside the open pass that is hard to defend.
- **Every direction pays.** Front, rear and both sides each hold deposits for both humans wherever there is real room.
- **There is more to fight with.** A Small map has about 72 strategic deposits, up from 52 in version 0.4.

## What stays true

- **Two waterways, open from ocean to ocean.** They are mostly 3 to 5 tiles wide and run on either side of the humans' landmass. Ships can sail past the whole front.
- **A land front from turn 1.** Both humans share one landmass with three different passes between them. Land units cannot cross water before Shipbuilding, so water between the humans would rule out early land war.
- **One computer player on that landmass.** It is equally far from both humans, within one tile on foot, and usually 16 to 22 tiles away. The other two start across the water.
- **Smaller rivers, 2 to 3 tiles wide, with lakes.** Those on the shared landmass end in a lake, so they narrow the front and never cut it.
- **War prizes.** Oil, aluminum and uranium lie towards the front and across the water, never safe at home.
- **Bridge spots.** At least four one-tile narrows, with a clear shallow water tile and flat banks. They suit a bridge built by a Military Engineer, which the warfare plan covers. The map works without that feature.

## Fairness

Some things are dealt out equally. Others are measured, and a map outside the limits is rolled again, up to 80 times. If none passes, the closest one is used.

| Compared between the two humans | Rule |
| --- | --- |
| Hills, forest and grassland in the two rings around the capital | Identical mix, arranged differently |
| Capital | Plains hills beside a river for both |
| Luxuries and early strategic resources near home | Same types, same distance |
| Other resources, including the richer distant ones | Dealt in pairs of the same type, distances within 1 tile. Strategic totals usually came out within 1 deposit, and 6 apart at worst |
| Land within 6 tiles | Within 6 tiles of land, out of 126 |
| Land closer to you than to your rival | Within 5% |
| The same, weighted by quality | Within 6% |
| Hills on that land | Within 15% |
| Room for cities | Within 2 cities |
| Walk to the shared computer player, and to the front | Within 1 tile |
| Walk to each of the three passes | Within 2 tiles |
| Distance to the nearest waterway | Within 1 tile |
| Distance to any water ships can use | Within 2 tiles |
| Distance to the nearest bridge spot | Within 3 tiles |
| River tiles at home | Within 8 |
| Other computer players and city-states | Balanced in pairs, distances within 1 or 2 tiles where there is room |

Natural wonders exist once each, so they go where both humans are equally far away.

## Trade-offs

- **Fairness is close, and no longer exact.** The shape of the land can still suit one player's plan better.
- **The computer player may still settle a pass.** The richer center gives it more reason to. Whether it does needs a real game.
- **Leads can grow faster.** Whoever holds the center gets more units. Exposed deposits and a solid capital should limit that, and only real games will show whether they do.
- **Terrain preferences are ignored.** Better Balanced Maps moves some civs toward coast, desert or tundra. Rivals gives both humans the same kind of start.
- **The two computer players across the water will rarely invade.** They are trade partners and prizes.
- **A single warship can block a one-tile narrows**, and a rival's borders can close a waterway in peacetime.
- **Luck remains.** Computer leaders, floods, eruptions and barbarian camps are decided by the game.
- **Use Small or Standard.** Duel has no waterways and cannot hold more than a few computer players.
- **Loading may take longer.** Finding a fair map took about 2 seconds on average, and 10 to 12 at worst across all batches. The time in the game is unknown.

## Working with the other mods

- Rivals is a separate mod with its own script and copies no code from Better Balanced Maps.
- Better Balanced Maps lists other map mods as incompatible. Rivals replaces none of its files, but the two have not been tested together.
- Better Balanced Maps will probably show "This map is not supported by BBM" on turn 1. That only means its start placement is not in use. Its extra map options stay visible in the lobby and do nothing on Rivals.

## Online safety

A [modder's report](https://forums.civfanatics.com/threads/1-0-12-9-possible-cause-of-mp-descync-rng-from-table-sort-in-map-generation.674238) describes how a map script could give two players different maps from the same seed when a sort leaves ties. In Rivals, every sort breaks ties, all randomness comes from the game's own generator, and no functions are used that may round differently between computers. The fairness checks follow the same rules, so both computers reject and accept the same maps.

## Tests so far

The script ran against a stand-in for the game that rejects unknown calls, using rules from a real game database. That database was a Rise and Fall one, so the Gathering Storm features were filled in by hand. A separate program then measured the finished maps. Neither program is in this repository, because they read the game's own data. A change to the script needs a new test before these checks can be repeated.

| Check | Result |
| --- | --- |
| 120 Small maps, 3 computer players, 9 city-states | No broken maps, all within the limits |
| 20 Standard maps | No broken maps, all within the limits |
| 40 maps with mixed sizes and player counts | No broken maps. 14 outside the limits, all on Duel or Tiny |
| Same seed twice, 9 seeds | Identical maps |
| Lobby settings inserted into a copy of the real setup database | Accepted |

"Broken" means a start cut off, a waterway closed to ships, a bridge spot blocked, unequal openings, a pass that is missing or the wrong kind, a thin capital, a direction without deposits, or a missing strategic resource.

## First test in the game

1. Enable Rivals alone with Gathering Storm. Start a solo game on Small, check that the map loads, and note how long it takes.
2. In `Lua.log`, find the lines starting `RIVALS fairness`. Each compares the two sides and ends in `ok`.
3. Repeat with Better Balanced Game and Better Balanced Maps enabled.
4. Start an online game between the two Macs. Compare those log lines, then play 20 turns, save and reload.
